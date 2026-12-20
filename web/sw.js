const ASSET_MANIFEST = /*__ASSET_MANIFEST__*/;
const CACHE_VERSION = /*__CACHE_VERSION__*/;

const CACHE_PREFIX = 'murdoku-assets-';
const CACHE_NAME = `${CACHE_PREFIX}${CACHE_VERSION}`;
const MANIFEST_ENTRY_PATH = '__murdoku_manifest__.json';
const INDEX_DOCUMENT_PATH = 'index.html';
const SKIP_WAITING_MESSAGE_TYPE = 'SKIP_WAITING';

function resolveScopedUrl(relativePath) {
  return new URL(relativePath, self.registration.scope).href;
}

async function collectReusableCaches() {
  const manifestUrl = resolveScopedUrl(MANIFEST_ENTRY_PATH);
  const reusableCaches = new Map();
  const existingNames = await caches.keys();

  for (const name of existingNames) {
    if (!name.startsWith(CACHE_PREFIX) || name === CACHE_NAME) {
      continue;
    }
    const cache = await caches.open(name);
    const manifestResponse = await cache.match(manifestUrl);
    if (!manifestResponse) {
      continue;
    }
    let previousManifest;
    try {
      previousManifest = await manifestResponse.json();
    } catch {
      continue;
    }
    for (const [relativePath, previousHash] of Object.entries(previousManifest)) {
      if (
        ASSET_MANIFEST[relativePath] === previousHash &&
        !reusableCaches.has(relativePath)
      ) {
        reusableCaches.set(relativePath, cache);
      }
    }
  }

  return reusableCaches;
}

async function precacheAssets() {
  const cache = await caches.open(CACHE_NAME);
  const reusableCaches = await collectReusableCaches();
  const entries = Object.entries(ASSET_MANIFEST);

  await Promise.all(
    entries.map(async ([relativePath]) => {
      const assetUrl = resolveScopedUrl(relativePath);
      const previousCache = reusableCaches.get(relativePath);
      if (previousCache) {
        const cachedResponse = await previousCache.match(assetUrl);
        if (cachedResponse) {
          await cache.put(assetUrl, cachedResponse.clone());
          return;
        }
      }

      const response = await fetch(assetUrl, { cache: 'no-cache' });
      if (!response || !response.ok) {
        const status = response ? response.status : 'no response';
        throw new Error(`Failed to precache ${relativePath}: ${status}`);
      }
      await cache.put(assetUrl, response);
    }),
  );

  const manifestUrl = resolveScopedUrl(MANIFEST_ENTRY_PATH);
  await cache.put(
    manifestUrl,
    new Response(JSON.stringify(ASSET_MANIFEST), {
      headers: { 'Content-Type': 'application/json' },
    }),
  );
}

async function deleteObsoleteCaches() {
  const existingNames = await caches.keys();
  await Promise.all(
    existingNames
      .filter((name) => name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME)
      .map((name) => caches.delete(name)),
  );
}

async function serveNavigate(request) {
  const cache = await caches.open(CACHE_NAME);
  const cachedIndex = await cache.match(resolveScopedUrl(INDEX_DOCUMENT_PATH));
  if (cachedIndex) {
    return cachedIndex;
  }
  return fetch(request);
}

async function serveStaticAsset(request) {
  const cache = await caches.open(CACHE_NAME);
  const cached = await cache.match(request);
  if (cached) {
    return cached;
  }
  if (request.url === self.registration.scope) {
    const cachedIndex = await cache.match(
      resolveScopedUrl(INDEX_DOCUMENT_PATH),
    );
    if (cachedIndex) {
      return cachedIndex;
    }
  }
  return fetch(request);
}

self.addEventListener('install', (event) => {
  // Stay in waiting state until the client requests activation so active sessions are not disrupted.
  event.waitUntil(precacheAssets());
});

self.addEventListener('message', (event) => {
  if (event.data && event.data.type === SKIP_WAITING_MESSAGE_TYPE) {
    self.skipWaiting();
  }
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      await deleteObsoleteCaches();
      await self.clients.claim();
    })(),
  );
});

self.addEventListener('fetch', (event) => {
  const { request } = event;
  if (request.method !== 'GET') {
    return;
  }

  const scopeUrl = new URL(self.registration.scope);
  const requestUrl = new URL(request.url);
  if (
    requestUrl.origin !== scopeUrl.origin ||
    !requestUrl.href.startsWith(scopeUrl.href)
  ) {
    return;
  }

  if (request.mode === 'navigate') {
    event.respondWith(serveNavigate(request));
    return;
  }

  event.respondWith(serveStaticAsset(request));
});
