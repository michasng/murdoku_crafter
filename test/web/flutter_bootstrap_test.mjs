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
  hasSplash = true,
  reducedMotion = false,
} = {}) {
  const windowListeners = new Map();
  const splashListeners = new Map();
  const classList = new Set();
  const scheduledTimers = new Map();
  let nextTimerId = 1;
  let loadCalls = 0;
  let splashRemoved = false;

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
    addEventListener(eventName, handler, options) {
      windowListeners.set(eventName, { handler, once: Boolean(options?.once) });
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
      if (id === 'splash' && hasSplash && !splashRemoved) {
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
      _flutter: flutterObject,
    });
  }

  function dispatchWindowEvent(eventName) {
    const entry = windowListeners.get(eventName);
    if (!entry) {
      return;
    }
    if (entry.once) {
      windowListeners.delete(eventName);
    }
    entry.handler();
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

  function flushTimers() {
    const pending = [...scheduledTimers.entries()];
    scheduledTimers.clear();
    for (const [, timer] of pending) {
      timer.callback();
    }
  }

  return {
    runBootstrap,
    dispatchWindowEvent,
    dispatchSplashEvent,
    flushTimers,
    get loadCalls() {
      return loadCalls;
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
    const env = createFakeEnvironment({ hasSplash: false });
    env.runBootstrap();

    assert.doesNotThrow(() => env.dispatchWindowEvent('flutter-first-frame'));
    assert.equal(env.activeTimerCount, 0);
  });
});
