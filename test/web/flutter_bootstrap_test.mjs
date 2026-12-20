import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { describe, it } from 'node:test';
import vm from 'node:vm';

const BOOTSTRAP_PATH = path.resolve(
  import.meta.dirname,
  '../../web/flutter_bootstrap.js',
);

function createFakeEnvironment({
  splashPresent = true,
  reducedMotion = false,
  serviceWorkerSupport = true,
  controlled = true,
  waitingWorker = null,
  registerError = null,
  navigationType = 'navigate',
} = {}) {
  const windowListeners = new Map();
  const splashListeners = new Map();
  const swContainerListeners = new Map();
  const registrationListeners = new Map();
  const classList = new Set();
  const scheduledTimers = new Map();
  const registerCalls = [];
  let nextTimerId = 1;
  let loadCalls = 0;
  let reloadCalls = 0;
  let splashRemoved = false;
  let registrationPromise = null;

  const registration = {
    waiting: waitingWorker,
    installing: null,
    addEventListener(eventName, handler) {
      registrationListeners.set(eventName, handler);
    },
  };

  const serviceWorkerContainer = {
    controller: controlled ? { state: 'activated' } : null,
    register(scriptUrl) {
      registerCalls.push(scriptUrl);
      registrationPromise = registerError
        ? Promise.reject(registerError)
        : Promise.resolve(registration);
      return registrationPromise;
    },
    addEventListener(eventName, handler) {
      swContainerListeners.set(eventName, handler);
    },
  };

  const navigatorObject = serviceWorkerSupport
    ? { serviceWorker: serviceWorkerContainer }
    : {};

  const splashElement = {
    classList: {
      add(className) {
        classList.add(className);
      },
      contains(className) {
        return classList.contains ? classList.contains(className) : classList.has(className);
      },
    },
    addEventListener(eventName, handler, options) {
      splashListeners.set(eventName, { handler, once: Boolean(options?.once) });
    },
    remove() {
      splashRemoved = true;
    },
  };

  const windowObject = {
    location: {
      reload() {
        reloadCalls += 1;
      },
    },
    addEventListener(eventName, handler, options) {
      const entries = windowListeners.get(eventName) ?? [];
      entries.push({ handler, once: Boolean(options?.once) });
      windowListeners.set(eventName, entries);
    },
    matchMedia(query) {
      return {
        matches:
          query === '(prefers-reduced-motion: reduce)' && reducedMotion,
      };
    },
    setTimeout(callback, delayMs) {
      const id = nextTimerId++;
      scheduledTimers.set(id, { callback, delayMs });
      return id;
    },
    clearTimeout(id) {
      scheduledTimers.delete(id);
    },
  };

  const documentObject = {
    getElementById(id) {
      if (id === 'splash' && splashPresent && !splashRemoved) {
        return splashElement;
      }
      return null;
    },
  };

  const flutterObject = {
    loader: {
      load() {
        loadCalls += 1;
      },
    },
  };

  function runBootstrap() {
    const rawSource = fs.readFileSync(BOOTSTRAP_PATH, 'utf8');
    assert.ok(
      rawSource.includes('{{flutter_js}}'),
      'Expected {{flutter_js}} placeholder in web/flutter_bootstrap.js',
    );
    assert.ok(
      rawSource.includes('{{flutter_build_config}}'),
      'Expected {{flutter_build_config}} placeholder in web/flutter_bootstrap.js',
    );

    const executableSource = rawSource
      .replace('{{flutter_js}}', '')
      .replace('{{flutter_build_config}}', '');

    vm.runInNewContext(executableSource, {
      window: windowObject,
      document: documentObject,
      navigator: navigatorObject,
      performance: {
        getEntriesByType: () => [{ type: navigationType }],
      },
      _flutter: flutterObject,
    });
  }

  function dispatchWindowEvent(eventName) {
    const entries = windowListeners.get(eventName);
    if (!entries) {
      return;
    }
    const remaining = [];
    for (const entry of [...entries]) {
      if (!entry.once) {
        remaining.push(entry);
      }
      entry.handler();
    }
    if (remaining.length > 0) {
      windowListeners.set(eventName, remaining);
    } else {
      windowListeners.delete(eventName);
    }
  }

  function dispatchSplashEvent(eventName) {
    const entry = splashListeners.get(eventName);
    if (!entry) {
      return;
    }
    if (entry.once) {
      splashListeners.delete(eventName);
    }
    entry.handler();
  }

  function dispatchRegistrationEvent(eventName) {
    const handler = registrationListeners.get(eventName);
    if (handler) {
      handler();
    }
  }

  function dispatchControllerChange() {
    const handler = swContainerListeners.get('controllerchange');
    if (handler) {
      handler();
    }
  }

  function flushTimers() {
    const pending = [...scheduledTimers.entries()];
    scheduledTimers.clear();
    for (const [, timer] of pending) {
      timer.callback();
    }
  }

  async function waitForRegistration() {
    if (registrationPromise) {
      try {
        await registrationPromise;
      } catch {
        // Expected when testing registration failures.
      }
    }
    await Promise.resolve();
  }

  return {
    windowObject,
    registration,
    serviceWorkerContainer,
    registerCalls,
    runBootstrap,
    dispatchWindowEvent,
    dispatchSplashEvent,
    dispatchRegistrationEvent,
    dispatchControllerChange,
    flushTimers,
    waitForRegistration,
    get loadCalls() {
      return loadCalls;
    },
    get reloadCalls() {
      return reloadCalls;
    },
    get splashClasses() {
      return [...classList];
    },
    get splashRemoved() {
      return splashRemoved;
    },
    get activeTimerCount() {
      return scheduledTimers.size;
    },
  };
}

function createFakeWorker(initialState = 'installing') {
  const listeners = new Map();
  const postedMessages = [];
  return {
    state: initialState,
    postedMessages,
    addEventListener(eventName, handler) {
      listeners.set(eventName, handler);
    },
    postMessage(message) {
      postedMessages.push(message);
    },
    transitionTo(nextState) {
      this.state = nextState;
      const handler = listeners.get('statechange');
      if (handler) {
        handler();
      }
    },
  };
}

describe('flutter_bootstrap', () => {
  it('loads Flutter via _flutter.loader.load', () => {
    const env = createFakeEnvironment();

    env.runBootstrap();

    assert.equal(env.loadCalls, 1);
  });

  it('fades out splash on flutter-first-frame and removes it on transitionend', () => {
    const env = createFakeEnvironment();
    env.runBootstrap();

    env.dispatchWindowEvent('flutter-first-frame');

    assert.deepEqual(env.splashClasses, ['splash-hidden']);
    assert.equal(env.splashRemoved, false);

    env.dispatchSplashEvent('transitionend');

    assert.equal(env.splashRemoved, true);
    assert.equal(env.activeTimerCount, 0);
  });

  it('removes splash via fallback timer when transitionend never fires', () => {
    const env = createFakeEnvironment();
    env.runBootstrap();

    env.dispatchWindowEvent('flutter-first-frame');
    assert.equal(env.splashRemoved, false);

    env.flushTimers();

    assert.equal(env.splashRemoved, true);
  });

  it('removes splash immediately when prefers-reduced-motion is enabled', () => {
    const env = createFakeEnvironment({ reducedMotion: true });
    env.runBootstrap();

    env.dispatchWindowEvent('flutter-first-frame');

    assert.equal(env.splashRemoved, true);
    assert.equal(env.activeTimerCount, 0);
  });

  it('ignores flutter-first-frame when splash element is absent', () => {
    const env = createFakeEnvironment({ splashPresent: false });
    env.runBootstrap();

    assert.doesNotThrow(() => env.dispatchWindowEvent('flutter-first-frame'));
    assert.equal(env.activeTimerCount, 0);
  });

  it('registers sw.js and exposes __murdokuUpdate bridge', async () => {
    const env = createFakeEnvironment();

    env.runBootstrap();
    await env.waitForRegistration();

    assert.deepEqual(env.registerCalls, ['sw.js']);
    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, false);
  });

  it('ignores service worker registration errors gracefully', async () => {
    const env = createFakeEnvironment({
      registerError: new Error('SyntaxError in dev mode'),
    });

    assert.doesNotThrow(() => env.runBootstrap());
    await env.waitForRegistration();

    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, false);
  });

  it('detects an already-waiting service worker when a controller exists', async () => {
    const waitingWorker = createFakeWorker('installed');
    const env = createFakeEnvironment({
      controlled: true,
      waitingWorker,
    });
    let notifications = 0;

    env.runBootstrap();
    env.windowObject.__murdokuUpdate.subscribe(() => {
      notifications += 1;
    });
    await env.waitForRegistration();

    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, true);
    assert.equal(notifications, 1);
  });

  it('signals update available on updatefound -> installed only when a controller exists', async () => {
    const env = createFakeEnvironment({ controlled: true });
    const installingWorker = createFakeWorker('installing');
    let notifications = 0;

    env.runBootstrap();
    const unsubscribe = env.windowObject.__murdokuUpdate.subscribe(() => {
      notifications += 1;
    });
    await env.waitForRegistration();

    env.registration.installing = installingWorker;
    env.dispatchRegistrationEvent('updatefound');
    installingWorker.transitionTo('installed');

    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, true);
    assert.equal(notifications, 1);

    unsubscribe();
    installingWorker.transitionTo('installed');
    assert.equal(notifications, 1);
  });

  it('does not signal update available on first install when no controller exists', async () => {
    const env = createFakeEnvironment({ controlled: false });
    const installingWorker = createFakeWorker('installing');
    let notifications = 0;

    env.runBootstrap();
    env.windowObject.__murdokuUpdate.subscribe(() => {
      notifications += 1;
    });
    await env.waitForRegistration();

    env.registration.installing = installingWorker;
    env.dispatchRegistrationEvent('updatefound');
    installingWorker.transitionTo('installed');
    env.dispatchControllerChange();

    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, false);
    assert.equal(notifications, 0);
    assert.equal(env.reloadCalls, 0);
  });

  it('activates an already-waiting service worker on explicit reload', async () => {
    const waitingWorker = createFakeWorker('installed');
    const env = createFakeEnvironment({
      waitingWorker,
      navigationType: 'reload',
    });

    env.runBootstrap();
    await env.waitForRegistration();

    assert.deepEqual(
      waitingWorker.postedMessages.map((message) => message.type),
      ['SKIP_WAITING'],
    );
    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, false);

    env.dispatchControllerChange();
    assert.equal(env.reloadCalls, 1);
  });

  it('activates a newly installed service worker on explicit reload before first frame', async () => {
    const env = createFakeEnvironment({ navigationType: 'reload' });
    const installingWorker = createFakeWorker('installing');
    let notifications = 0;

    env.runBootstrap();
    env.windowObject.__murdokuUpdate.subscribe(() => {
      notifications += 1;
    });
    await env.waitForRegistration();

    env.registration.installing = installingWorker;
    env.registration.waiting = installingWorker;
    env.dispatchRegistrationEvent('updatefound');
    installingWorker.transitionTo('installed');

    assert.deepEqual(
      installingWorker.postedMessages.map((message) => message.type),
      ['SKIP_WAITING'],
    );
    assert.equal(notifications, 0);
    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, false);

    env.dispatchControllerChange();
    assert.equal(env.reloadCalls, 1);
  });

  it('notifies listeners instead of auto-applying after first frame on reload', async () => {
    const env = createFakeEnvironment({ navigationType: 'reload' });
    const installingWorker = createFakeWorker('installing');
    let notifications = 0;

    env.runBootstrap();
    env.windowObject.__murdokuUpdate.subscribe(() => {
      notifications += 1;
    });
    await env.waitForRegistration();

    env.dispatchWindowEvent('flutter-first-frame');
    env.registration.installing = installingWorker;
    env.registration.waiting = installingWorker;
    env.dispatchRegistrationEvent('updatefound');
    installingWorker.transitionTo('installed');

    assert.deepEqual(installingWorker.postedMessages, []);
    assert.equal(notifications, 1);
    assert.equal(env.windowObject.__murdokuUpdate.updateAvailable, true);
  });

  it('posts SKIP_WAITING on applyUpdate and reloads once on controllerchange', async () => {
    const waitingWorker = createFakeWorker('installed');
    const env = createFakeEnvironment({
      controlled: true,
      waitingWorker,
    });

    env.runBootstrap();
    await env.waitForRegistration();

    env.windowObject.__murdokuUpdate.applyUpdate();

    assert.equal(waitingWorker.postedMessages.length, 1);
    assert.equal(waitingWorker.postedMessages[0].type, 'SKIP_WAITING');
    assert.equal(env.reloadCalls, 0);

    env.dispatchControllerChange();
    env.dispatchControllerChange();

    assert.equal(env.reloadCalls, 1);
  });
});
