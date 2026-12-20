{{flutter_js}}
{{flutter_build_config}}

(function () {
  const SPLASH_ELEMENT_ID = 'splash';
  const SPLASH_HIDDEN_CLASS = 'splash-hidden';
  const SPLASH_REMOVE_FALLBACK_MS = 350;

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

  window.addEventListener('flutter-first-frame', dismissSplash, { once: true });

  _flutter.loader.load();
})();
