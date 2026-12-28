// Motion kit from Forgeloom's professional-web-design skill: <script src="motion.js" defer>.
// Reveals, mounts and plays things as they come near the viewport. No dependencies.
(() => {
  const still = matchMedia('(prefers-reduced-motion: reduce)');

  // Runs `fn(element)` once, when it comes within `margin` of the viewport.
  const whenNear = (elements, margin, fn) => {
    const io = new IntersectionObserver((entries) => {
      for (const e of entries) {
        if (e.isIntersecting) { io.unobserve(e.target); fn(e.target); }
      }
    }, { rootMargin: margin });
    elements.forEach((el) => io.observe(el));
  };

  // 1. Reveal. Only what starts below the viewport is hidden, so the first paint never flashes.
  document.querySelectorAll('[data-reveal-group]').forEach((group) =>
    [...group.children].forEach((child, i) => {
      child.style.setProperty('--i', Math.min(i, 8));
      if (!child.hasAttribute('data-reveal')) child.setAttribute('data-reveal', '');
    }));
  const below = [...document.querySelectorAll('[data-reveal]')]
    .filter((el) => el.getBoundingClientRect().top > innerHeight);
  below.forEach((el) => el.classList.add('m-wait'));
  whenNear(below, '0px', (el) => {
    el.classList.replace('m-wait', 'm-in');
    el.addEventListener('animationend', (e) => { if (e.target === el) el.classList.remove('m-in'); });
  });

  // 2. Mount. <div data-mount="/js/chart.js"> imports the module when it is one screen away and calls
  // its default export with the element. What is inside the div is the fallback, and stays on failure.
  whenNear(document.querySelectorAll('[data-mount]'), '100% 0px', async (el) => {
    try {
      const module = await import(new URL(el.dataset.mount, document.baseURI));
      await module.default(el);
      el.dataset.mounted = 'true';
    } catch (error) {
      el.dataset.mounted = 'error';
      console.error(`Could not mount ${el.dataset.mount}`, error);
    }
  });

  // 3. Ambient video. <video data-ambient data-src="hero.mp4" poster="hero.avif" muted loop playsinline>
  // (and data-src-small="hero-mobile.mp4" for screens up to 640px)
  // loads after the page and plays only while visible. With reduced motion or data saver it stays on
  // the poster unless the visitor presses play.
  // <button data-ambient-toggle="video-id" aria-pressed="false"> pauses it (WCAG 2.2.2).
  // The button holds what the visitor wants, also before the video has loaded.
  const videos = document.querySelectorAll('video[data-ambient]');
  const buttonFor = (video) => document.querySelector(`[data-ambient-toggle="${video.id}"]`);
  const setPaused = (video, paused) => {
    video.toggleAttribute('data-paused', paused);
    buttonFor(video)?.setAttribute('aria-pressed', String(paused));
  };
  const play = (video) => {
    const small = video.dataset.srcSmall && matchMedia('(max-width: 640px)').matches;
    if (!video.src) video.src = small ? video.dataset.srcSmall : video.dataset.src;
    video.play().catch(() => {});
  };
  const onScreen = new IntersectionObserver((entries) => entries.forEach(({ target, isIntersecting }) => {
    if (isIntersecting && !target.hasAttribute('data-paused')) play(target); else target.pause();
  }));
  videos.forEach((video) => {
    if (still.matches || navigator.connection?.saveData) setPaused(video, true);
    buttonFor(video)?.addEventListener('click', () => {
      const pause = !video.hasAttribute('data-paused');
      setPaused(video, pause);
      if (pause) video.pause(); else play(video);
    });
  });
  still.addEventListener('change', () => videos.forEach((video) => {
    if (still.matches) { setPaused(video, true); video.pause(); }
  }));
  const watch = () => videos.forEach((video) => onScreen.observe(video));
  if (document.readyState === 'complete') watch(); else addEventListener('load', watch);
})();
