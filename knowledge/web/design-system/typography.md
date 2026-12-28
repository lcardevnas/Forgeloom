# Choosing the typography

Part of `professional-web-design`. Type carries more of a page's character than its color. It is chosen for the project's subject and shown in the mockups; it is never the font that comes to mind first.

## How to choose

1. **What the brand already has wins.** If the brand font has an open license, use it and look only for its companion. If it is commercial, say so and propose the closest open one.
2. **Name the voice** in two or three adjectives taken from the subject ("precise, sober, nautical"), and look at what is lettered in that world: signs, labels, instruments, book covers, maps.
3. **Say what the text has to do**: long reading, dense tables, a few huge words, code, forms. This decides the body face, before its looks.
4. **Pick the display face for the voice and the body face for the job**, then check that they go together: clearly different in structure (serif with sans, wide with narrow, or one variable family at its extremes) and alike in proportion or period. Two similar sans faces look like a mistake.
5. **Try them with the real headline and real data**, in at least two of the mockups with different pairs, and say why in a line. The user chooses by seeing them.

A theme's pair is its default. If the subject asks for another, keep the theme's colors and propose the pair in the mockup; once chosen, record it in `AGENTS.md` under the theme: `Fonts: <display> + <body>`. That line overrides the theme's.

## Starting points

Open-license families (check the license and language coverage of the version you download). They are for starting the search, not for taking the first in the row.

| Voice | Display | Body | Subjects |
| --- | --- | --- | --- |
| Literary, reflective | Newsreader, Fraunces, EB Garamond | Source Sans 3, or the same serif | Magazines, essays, publishers, culture |
| Refined, luxury | Cormorant Garamond, Instrument Serif | Figtree, DM Sans | Fashion, hotels, jewelry, architecture |
| Warm, handmade | Lora, Alegreya, Bitter | Work Sans, Nunito Sans | Food, crafts, shops, wellbeing |
| Technical, exact | Space Grotesk, IBM Plex Sans, JetBrains Mono (short headlines) | IBM Plex Sans, Inter | Developer tools, data, engineering |
| Institutional, trustworthy | Libre Franklin, Public Sans, Source Serif 4 | Public Sans, Source Sans 3 | Finance, health, law, public services |
| Energetic, sporting | Archivo (wide or narrow), Barlow Condensed, Anton | Barlow, Archivo | Sport, events, automotive, news |
| Playful, close | Baloo 2, Bricolage Grotesque, Quicksand | Nunito, Figtree | Children, education, games, pets |
| Experimental, cultural | Syne, Unbounded, Bricolage Grotesque | DM Sans, Manrope | Music, art, festivals, portfolios |

Inter is a good body face for interfaces. As the display face it says nothing: use it there only if neutrality is the idea.

## Must include

- **Languages**: every character of the languages the site ships in (accents, ñ, €, and Cyrillic, Greek or Vietnamese when they apply), in all the weights used. Test with the longest and most accented real headline.
- **Figures**: `tabular-nums` where numbers line up or change, checking that the font has them; 0/O and 1/l/I told apart where there are codes or amounts.
- **At most 2 families**, plus a monospace if there is code. Two to four weights, or a variable file.
- **Size and spacing by role**: body 16-20 px with line height 1.5-1.7; display with line height 0.95-1.1 and tracking from -0.01 to -0.04em; small capitals and labels with positive tracking. Headings use the display's optical size if it has one.
- **Loading**: self-hosted `woff2`, subset to the languages used, `font-display: swap`, `preload` for the display face only, and a fallback adjusted with `size-adjust` and `ascent-override` so that the swap doesn't move the page. In all, aim for under about 150 KB.

## Must never

- Fake bold or italic: load the real style or don't use it (`font-synthesis: none` reveals it).
- Body text in a display, condensed, very light or script face.
- A font that is not free to distribute. Only open licenses (SIL OFL, Apache 2.0), read in the file you download and kept next to it in the repo; if the license reserves the font name, serve the files as the family publishes them. Commercial, trial and "free for personal use" fonts are out, also in a mockup, and so are Apple's system font files (`system-ui` in a font stack is fine).
- Download a font without the user's OK when they have to approve downloads; until then, say in the mockup which fallback is being seen.
