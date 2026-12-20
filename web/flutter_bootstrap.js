{{flutter_js}}
{{flutter_build_config}}

(function () {
  const SPLASH_ELEMENT_ID = 'splash';
  const SPLASH_HIDDEN_CLASS = 'splash-hidden';
  const SPLASH_REMOVE_FALLBACK_MS = 350;
  const SERVICE_WORKER_SCRIPT = 'sw.js';
  const SKIP_WAITING_MESSAGE = { type: 'SKIP_WAITING' };

  function dismissSplash() {
    const splash = document.getElementById(SPLASH_ELEMENT_ID);
    if (!splash) {
      return;
    }

    if (window.matchMedia?.('(prefers-reduced-motion: reduce)').matches) {
      splash.remove();
      return;
    }

    splash.classList.add(SPLASH_HIDDEN_CLASS);

    let fallbackTimerId = null;

    function removeSplash() {
      if (fallbackTimerId !== null) {
        window.clearTimeout(fallbackTimerId);
        fallbackTimerId = null;
      }
      splash.remove();
    }

    splash.addEventListener('transitionend', removeSplash, { once: true });
    fallbackTimerId = window.setTimeout(
      removeSplash,
      SPLASH_REMOVE_FALLBACK_MS,
    );
  }

  function setupServiceWorkerUpdates() {
    let waitingWorker = null;
    let applyRequested = false;
    let reloading = false;
    const listeners = new Set();
    // An explicit reload applies updates before the app renders, so a broken cached build cannot lock users out of the update banner.
    let autoApplyOnReload =
      typeof performance !== 'undefined' &&
      performance.getEntriesByType?.('navigation')?.[0]?.type === 'reload';

    if (autoApplyOnReload) {
      window.addEventListener(
        'flutter-first-frame',
        () => {
          autoApplyOnReload = false;
        },
        { once: true },
      );
    }

    function applyUpdate() {
      if (!waitingWorker) {
        return;
      }
      applyRequested = true;
      waitingWorker.postMessage(SKIP_WAITING_MESSAGE);
    }

    function markUpdateAvailable(worker) {
      waitingWorker = worker;
      if (autoApplyOnReload) {
        applyUpdate();
        return;
      }
      for (const listener of listeners) {
        listener();
      }
    }

    window.__murdokuUpdate = {
      get updateAvailable() {
        return waitingWorker !== null && !applyRequested;
      },
      subscribe(callback) {
        listeners.add(callback);
        return function unsubscribe() {
          listeners.delete(callback);
        };
      },
      applyUpdate,
    };

    if (
      typeof navigator === 'undefined' ||
      !('serviceWorker' in navigator) ||
      !navigator.serviceWorker
    ) {
      return;
    }

    const serviceWorker = navigator.serviceWorker;

    serviceWorker.addEventListener('controllerchange', () => {
      if (!applyRequested || reloading) {
        return;
      }
      reloading = true;
      window.location.reload();
    });

    async function registerServiceWorker() {
      try {
        const registration = await serviceWorker.register(
          SERVICE_WORKER_SCRIPT,
        );
        if (registration.waiting && serviceWorker.controller) {
          markUpdateAvailable(registration.waiting);
        }

        registration.addEventListener('updatefound', () => {
          const installing = registration.installing;
          if (!installing) {
            return;
          }
          installing.addEventListener('statechange', () => {
            if (installing.state === 'installed' && serviceWorker.controller) {
              markUpdateAvailable(registration.waiting || installing);
            }
          });
        });
      } catch {
        // Registration can fail during local development when the service worker template is not populated.
      }
    }

    registerServiceWorker();
  }

  window.addEventListener('flutter-first-frame', dismissSplash, { once: true });
  setupServiceWorkerUpdates();

  _flutter.loader.load();
})();
