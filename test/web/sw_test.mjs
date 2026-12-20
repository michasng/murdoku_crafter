import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { describe, it } from 'node:test';
import vm from 'node:vm';

const SW_PATH = path.resolve(import.meta.dirname, '../../web/sw.js');
const SCOPE_URL = 'https://example.github.io/murdoku_crafter/';

function createFakeResponse(body, { status = 200, headers = {} } = {}) {
  const ok = status >= 200 && status < 300;
  return {
    body,
    status,
    ok,
    headers,
    async text() {
      return String(body);
    },
    async json() {
      return JSON.parse(String(body));
    },
    clone() {
      return createFakeResponse(body, { status, headers: { ...headers } });
    },
  };
}

function createFakeCacheStorage(initialCaches = {}) {
  const store = new Map();

  for (const [cacheName, entries] of Object.entries(initialCaches)) {
    const entryMap = new Map();
    for (const [url, response] of Object.entries(entries)) {
      entryMap.set(url, response);
    }
    store.set(cacheName, entryMap);
  }

  function wrapCache(entryMap) {
    return {
      async match(request) {
        const key = typeof request === 'string' ? request : request.url;
        return entryMap.get(key);
      },
      async put(request, response) {
        const key = typeof request === 'string' ? request : request.url;
        entryMap.set(key, response);
      },
    };
  }

  return {
    store,
    api: {
      async open(cacheName) {
        if (!store.has(cacheName)) {
          store.set(cacheName, new Map());
        }
        return wrapCache(store.get(cacheName));
      },
      async keys() {
        return [...store.keys()];
      },
      async delete(cacheName) {
        return store.delete(cacheName);
      },
    },
  };
}

function loadServiceWorker({
  manifest,
  version,
  initialCaches = {},
  networkResponses = {},
}) {
  const listeners = new Map();
  const fetchCalls = [];
  let skipWaitingCalls = 0;
  let claimCalls = 0;

  const cacheStorage = createFakeCacheStorage(initialCaches);

  const selfObject = {
    registration: { scope: SCOPE_URL },
    clients: {
      async claim() {
        claimCalls += 1;
      },
    },
    async skipWaiting() {
      skipWaitingCalls += 1;
    },
    addEventListener(type, handler) {
      listeners.set(type, handler);
    },
  };

  async function fakeFetch(request, options) {
    const url = typeof request === 'string' ? request : request.url;
    fetchCalls.push({ url, options });
    if (url in networkResponses) {
      return networkResponses[url];
    }
    return createFakeResponse(`network:${url}`, { status: 200 });
  }

  const rawSource = fs.readFileSync(SW_PATH, 'utf8');
  assert.ok(
    rawSource.includes('/*__ASSET_MANIFEST__*/'),
    'Expected /*__ASSET_MANIFEST__*/ placeholder in web/sw.js',
  );
  assert.ok(
    rawSource.includes('/*__CACHE_VERSION__*/'),
    'Expected /*__CACHE_VERSION__*/ placeholder in web/sw.js',
  );

  const executableSource = rawSource
    .replace('/*__ASSET_MANIFEST__*/', JSON.stringify(manifest))
    .replace('/*__CACHE_VERSION__*/', JSON.stringify(version));

  vm.runInNewContext(executableSource, {
    self: selfObject,
    caches: cacheStorage.api,
    fetch: fakeFetch,
    Response: function FakeResponse(body, init) {
      return createFakeResponse(body, init);
    },
    URL,
  });

  async function dispatchLifecycleEvent(type) {
    const handler = listeners.get(type);
    assert.ok(handler, `Expected ${type} listener to be registered`);
    let waitedPromise = Promise.resolve();
    handler({
      waitUntil(promise) {
        waitedPromise = promise;
      },
    });
    await waitedPromise;
  }

  function dispatchMessageEvent(data) {
    const handler = listeners.get('message');
    assert.ok(handler, 'Expected message listener to be registered');
    handler({ data });
  }

  async function dispatchFetchEvent({
    url,
    method = 'GET',
    mode = 'cors',
  }) {
    const handler = listeners.get('fetch');
    assert.ok(handler, 'Expected fetch listener to be registered');
    let responded = false;
    let responsePromise = null;
    handler({
      request: { url, method, mode },
      respondWith(promise) {
        responded = true;
        responsePromise = promise;
      },
    });
    if (!responded) {
      return { responded: false, response: null };
    }
    return { responded: true, response: await responsePromise };
  }

  return {
    cacheStorage,
    fetchCalls,
    dispatchLifecycleEvent,
    dispatchMessageEvent,
    dispatchFetchEvent,
    get skipWaitingCalls() {
      return skipWaitingCalls;
    },
    get claimCalls() {
      return claimCalls;
    },
  };
}

describe('service worker (web/sw.js)', () => {
  it('precaches all assets with no-cache on install and does not skipWaiting', async () => {
    const sw = loadServiceWorker({
      manifest: {
        'index.html': 'hash-index-1',
        'assets/assets/assets.pak': 'hash-pak-1',
      },
      version: 'v1',
    });

    await sw.dispatchLifecycleEvent('install');

    assert.equal(sw.skipWaitingCalls, 0);
    assert.equal(sw.fetchCalls.length, 2);
    for (const call of sw.fetchCalls) {
      assert.equal(call.options?.cache, 'no-cache');
    }
    const cache = sw.cacheStorage.store.get('murdoku-assets-v1');
    assert.ok(cache, 'Expected versioned cache to be created');
    assert.equal(
      (await cache.get(`${SCOPE_URL}index.html`).text()),
      `network:${SCOPE_URL}index.html`,
    );
    assert.equal(
      (await cache.get(`${SCOPE_URL}assets/assets/assets.pak`).text()),
      `network:${SCOPE_URL}assets/assets/assets.pak`,
    );
  });

  it('reuses unchanged cached assets from previous cache and only fetches changed or new files', async () => {
    const previousManifest = {
      'index.html': 'hash-index-1',
      'assets/assets/assets.pak': 'hash-pak-1',
      'main.dart.wasm': 'hash-wasm-1',
    };
    const sw = loadServiceWorker({
      manifest: {
        'index.html': 'hash-index-2',
        'assets/assets/assets.pak': 'hash-pak-1',
        'main.dart.wasm': 'hash-wasm-1',
        'new-file.js': 'hash-new-1',
      },
      version: 'v2',
      initialCaches: {
        'murdoku-assets-v1': {
          [`${SCOPE_URL}__murdoku_manifest__.json`]: createFakeResponse(
            JSON.stringify(previousManifest),
          ),
          [`${SCOPE_URL}index.html`]: createFakeResponse('old-index'),
          [`${SCOPE_URL}assets/assets/assets.pak`]: createFakeResponse(
            'cached-pak',
          ),
          [`${SCOPE_URL}main.dart.wasm`]: createFakeResponse('cached-wasm'),
        },
      },
      networkResponses: {
        [`${SCOPE_URL}index.html`]: createFakeResponse('new-index'),
        [`${SCOPE_URL}new-file.js`]: createFakeResponse('new-js'),
      },
    });

    await sw.dispatchLifecycleEvent('install');

    const fetchedUrls = sw.fetchCalls.map((call) => call.url).sort();
    assert.deepEqual(fetchedUrls, [
      `${SCOPE_URL}index.html`,
      `${SCOPE_URL}new-file.js`,
    ]);

    const newCache = sw.cacheStorage.store.get('murdoku-assets-v2');
    assert.equal(await newCache.get(`${SCOPE_URL}index.html`).text(), 'new-index');
    assert.equal(
      await newCache.get(`${SCOPE_URL}assets/assets/assets.pak`).text(),
      'cached-pak',
    );
    assert.equal(
      await newCache.get(`${SCOPE_URL}main.dart.wasm`).text(),
      'cached-wasm',
    );
    assert.equal(await newCache.get(`${SCOPE_URL}new-file.js`).text(), 'new-js');
  });

  it('rejects install when a precache fetch returns a non-OK status', async () => {
    const sw = loadServiceWorker({
      manifest: { 'index.html': 'hash-1' },
      version: 'v1',
      networkResponses: {
        [`${SCOPE_URL}index.html`]: createFakeResponse('error', {
          status: 500,
        }),
      },
    });

    await assert.rejects(
      () => sw.dispatchLifecycleEvent('install'),
      /500/,
    );
  });

  it('calls skipWaiting only when receiving SKIP_WAITING message', () => {
    const sw = loadServiceWorker({
      manifest: { 'index.html': 'hash-1' },
      version: 'v1',
    });

    sw.dispatchMessageEvent({ type: 'OTHER' });
    sw.dispatchMessageEvent(null);
    assert.equal(sw.skipWaitingCalls, 0);

    sw.dispatchMessageEvent({ type: 'SKIP_WAITING' });
    assert.equal(sw.skipWaitingCalls, 1);
  });

  it('deletes obsolete murdoku caches on activate and claims clients', async () => {
    const sw = loadServiceWorker({
      manifest: { 'index.html': 'hash-2' },
      version: 'v2',
      initialCaches: {
        'murdoku-assets-v1': {},
        'murdoku-assets-v2': {},
        'unrelated-cache': {},
      },
    });

    await sw.dispatchLifecycleEvent('activate');

    assert.equal(sw.cacheStorage.store.has('murdoku-assets-v1'), false);
    assert.equal(sw.cacheStorage.store.has('murdoku-assets-v2'), true);
    assert.equal(sw.cacheStorage.store.has('unrelated-cache'), true);
    assert.equal(sw.claimCalls, 1);
  });

  it('serves precached assets cache-first and falls back to network when missing', async () => {
    const sw = loadServiceWorker({
      manifest: { 'assets/assets/assets.pak': 'hash-pak' },
      version: 'v1',
      initialCaches: {
        'murdoku-assets-v1': {
          [`${SCOPE_URL}assets/assets/assets.pak`]: createFakeResponse(
            'cached-pak',
          ),
        },
      },
      networkResponses: {
        [`${SCOPE_URL}uncached.js`]: createFakeResponse('from-network'),
      },
    });

    const cachedResult = await sw.dispatchFetchEvent({
      url: `${SCOPE_URL}assets/assets/assets.pak`,
    });
    assert.equal(cachedResult.responded, true);
    assert.equal(await cachedResult.response.text(), 'cached-pak');
    assert.equal(sw.fetchCalls.length, 0);

    const uncachedResult = await sw.dispatchFetchEvent({
      url: `${SCOPE_URL}uncached.js`,
    });
    assert.equal(uncachedResult.responded, true);
    assert.equal(await uncachedResult.response.text(), 'from-network');
    assert.equal(sw.fetchCalls.length, 1);
  });

  it('serves cached index.html for SPA navigation requests', async () => {
    const sw = loadServiceWorker({
      manifest: { 'index.html': 'hash-index' },
      version: 'v1',
      initialCaches: {
        'murdoku-assets-v1': {
          [`${SCOPE_URL}index.html`]: createFakeResponse('<html>app</html>'),
        },
      },
    });

    const result = await sw.dispatchFetchEvent({
      url: `${SCOPE_URL}puzzle/abc-123`,
      mode: 'navigate',
    });

    assert.equal(result.responded, true);
    assert.equal(await result.response.text(), '<html>app</html>');
    assert.equal(sw.fetchCalls.length, 0);
  });

  it('ignores non-GET and cross-origin or out-of-scope requests', async () => {
    const sw = loadServiceWorker({
      manifest: { 'index.html': 'hash-index' },
      version: 'v1',
    });

    const postResult = await sw.dispatchFetchEvent({
      url: `${SCOPE_URL}index.html`,
      method: 'POST',
    });
    assert.equal(postResult.responded, false);

    const crossOriginResult = await sw.dispatchFetchEvent({
      url: 'https://other.example.com/file.js',
    });
    assert.equal(crossOriginResult.responded, false);

    const outOfScopeResult = await sw.dispatchFetchEvent({
      url: 'https://example.github.io/other-app/index.html',
    });
    assert.equal(outOfScopeResult.responded, false);
  });
});
