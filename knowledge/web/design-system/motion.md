# Motion and loading on scroll

Part of `professional-web-design`. The kit is two small files with no dependencies: `assets/motion.css` (tokens, keyframes, utilities) and `assets/motion.js` (reveals, lazy mounts, ambient video) in the skill's folder. Copy them into the project and override the tokens with those of the theme. In a project that already has a motion library, use that library with these rules and don't add the kit.

**Rule: nothing changes on screen in a single frame, and every movement explains something** (what arrived, what changed, what you pressed). If you can't say what it explains, take it out.

## Which one to use

| What happens | Motion | How |
| --- | --- | --- |
| Hover, focus, color, state | ease, `--dur-state` | Already on every control in `motion.css` |
| Press | spring | `.m-press` |
| Card under the pointer | spring | `.m-lift`, with the shadow growing |
| Hero on load | staggered keyframes | `.m-enter` with `style="--i:1"`; the LCP element takes `.m-enter-lcp` |
| Section comes into view | keyframes, once | `data-reveal` (`fade`, `scale`, `wipe`), `data-reveal-group` to stagger the children |
| Depth while scrolling | linked to the scroll | `.m-drift` with `--drift: 24px`, on decorative layers only |
| Page to page | view transition | Automatic between same-origin pages; give the shared element the same `view-transition-name` on both |
| List filtered, item to detail in place | view transition | `document.startViewTransition(() => update())`, checking that it exists |
| Dialog, popover, menu | ease out, from its trigger | `@starting-style` with `transition-behavior: allow-discrete`, so it also animates on closing |
| Accordion | ease in and out | `grid-template-rows: 0fr` to `1fr` |
| Loading to content | cross-fade | A skeleton with the final dimensions |
| Signature moment | keyframes | Your own `@keyframes` or `element.animate()`, with several beats |

Springs for what is touched or moves, ease out for arrivals, ease in and out for morphs, keyframes for sequences. `linear` only when linked to the scroll or for a continuous spin. Vary the reveals by meaning (a photo wipes, a figure scales, text fades): the same fade-up on everything is what gives a template away.

Animate `transform` (`translate`, `scale`, `rotate`), `opacity`, `clip-path` and colors. Never `width`, `height`, `top`, `margin` or `transition: all`. Don't hijack the scroll, and don't make people wait to read or click.

## Loading as people scroll

The page always loads progressively, in four layers:

1. **The first screen**: complete in the HTML, with its critical CSS. The LCP image or poster has `fetchpriority="high"` and is never lazy.
2. **Images and iframes below**: `loading="lazy"`, `decoding="async"`, `width` and `height`, and `srcset`/`sizes`.
3. **Sections below**: their content is in the HTML (search engines, find in page and people without JavaScript need it), wrapped in `.m-defer` with a realistic `--defer-height` so the browser skips their layout, and with `data-reveal` for the entrance. Don't put `.m-defer` and `data-reveal` on the same element: reveal the children.
4. **Heavy modules** (charts, maps, 3D, embeds, comments): `data-mount="/js/chart.js"`, which imports the module one screen before it is seen. A useful fallback with the final size goes inside.

Long lists load by pages when nearing the end, with a real "Load more" link as the base, the URL updated and the footer still reachable.

## Film heroes with HyperFrames

[HyperFrames](https://github.com/heygen-com/hyperframes) (Apache-2.0) renders an HTML composition with seekable animations (GSAP, CSS, Lottie, Three.js, WAAPI) to a video file. Use it when the hero, or one key section, needs choreography or detail that would stutter or weigh too much live. If CSS or SVG gets there, use CSS or SVG. At most one or two films per page.

1. **Suggest it, with the reason.** When a film would clearly lift the page, say so with the mockups, once per project, whether or not FFmpeg is there (`ffmpeg -version`, `node -v`). Tell the user:
   - **What it adds**: scenes a browser can't draw smoothly live (water, light, particles, 3D, footage) shown on any phone as a light video, always the same and without using up the visitor's processor.
   - **Why FFmpeg**: HyperFrames draws the frames and FFmpeg turns them into the video, the lighter mobile cut and the poster. It is free and also compresses any other video on the site.
   - **What it takes**: `brew install ffmpeg` on macOS (on other systems, the package manager's), Node.js 22.19+, and a headless Chrome that HyperFrames downloads on the first render. None of it goes into the site.
   - **Without it**: the hero is done in CSS, SVG or canvas, which is enough for most ideas. Say what is lost in this one.

   Then wait for the OK. Never install on your own, and if they say no, don't insist.
2. **Compose** outside the web app's source (for example in `media/hero/`), with the site's own colors and fonts. `init` also installs its own agent skills in the user's home folder unless told not to, and the tool sends usage data by default: use `--skip-skills`, and turn the usage data off unless the user wants it.

```bash
export HYPERFRAMES_NO_TELEMETRY=1
npx hyperframes init hero --non-interactive --skip-skills && cd hero
npx hyperframes lint
npx hyperframes render --quality draft --fps 10 --output draft.mp4    # look at it before the good one
npx hyperframes render --quality high --fps 30 --output master.mp4
```

   Everything moves from one paused GSAP timeline registered in `window.__timelines`; a canvas or WebGL scene draws from the timeline's time in `onUpdate`. No CSS transitions, timers or `Math.random()`. The rest of the rules are in the `AGENTS.md` that `init` writes: read it.
3. **Finish it for the web.** A silent loop of 6-12 s whose last frame meets the first (use whole cycles), with a calm area for the text. Look at several frames, not only the first:

```bash
ffmpeg -i master.mp4 -vf "select='not(mod(n,60))',scale=720:-1,tile=2x2" -frames:v 1 frames.png
ffmpeg -i master.mp4 -an -c:v libx264 -preset slow -crf 27 -pix_fmt yuv420p -movflags +faststart hero.mp4
ffmpeg -i master.mp4 -an -vf "crop=ih*3/4:ih,scale=720:-2" -c:v libx264 -preset slow -crf 28 -pix_fmt yuv420p -movflags +faststart hero-mobile.mp4
ffmpeg -i master.mp4 -frames:v 1 -c:v libsvtav1 -crf 32 hero.avif
```

   The mobile crop above is centered: move it (`crop=w:h:x:y`), or compose a portrait version, until what the film tells and the calm area for the text both fit. Look at it at 390 px with the text on top.

   Aim for under 2 MB on desktop and 1 MB on mobile. If it goes over, take out grain and fine noise first, which are what weighs most.
4. Embed it as an ambient video. The poster is the first frame, carries the LCP and is what people see with reduced motion or data saver, unless they press play:

```html
<video id="hero-film" data-ambient data-src="/media/hero.mp4" data-src-small="/media/hero-mobile.mp4" poster="/media/hero.avif"
       width="1920" height="1080" muted loop playsinline preload="none" aria-hidden="true"></video>
<button data-ambient-toggle="hero-film" aria-pressed="false">Pause animation</button>
```

The button is required for anything that moves by itself for more than 5 seconds (WCAG 2.2.2). Text and actions stay in HTML, over an area of the film where their contrast has been measured on the worst frame.

## Reduced motion and no JavaScript

- `prefers-reduced-motion: reduce` keeps short fades and removes travel, scale, parallax, loops and film. The kit does it already; whatever you add does it too.
- Nothing is hidden waiting for a script: only `motion.js` adds the hidden state, and only to what starts below the viewport.
- No flashing more than three times per second.

## Checking it

In a browser: scroll slowly, then jump to the end and come back; follow an in-page link; press and release quickly; go back and forward; emulate reduced motion; turn JavaScript off. In the network panel, images and modules from below must not load before scrolling. Say what you checked and what you could not.
