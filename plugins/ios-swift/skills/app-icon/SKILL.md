---
name: app-icon
description: Apply whenever an app icon is defined, designed, generated, replaced or reviewed for a macOS, iOS, iPadOS, watchOS or tvOS app — layered Icon Composer (.icon) files with Default, Dark and tinted (Mono) appearances on iOS, iPadOS and macOS, a .icon file on watchOS, and a layered image stack on tvOS — even if the user only says "logo for the app" or "add an icon".
---

# app-icon

**Objective**: App icons that the system can render on every platform and appearance the app ships to, built from layers and never from one flat PNG.

## Must include

| Platform | Format | Canvas | Appearances to define |
|---|---|---|---|
| iOS, iPadOS, macOS | Icon Composer `.icon` | 1024×1024 | Default (light), Dark and Mono (the system renders tinted and clear from it) |
| watchOS | Icon Composer `.icon` | 1088×1088 | One: watchOS has no dark or tinted icons |
| tvOS | Image stack in the asset catalog, 2 to 5 layers | 800×480 | One: Icon Composer does not build tvOS icons and tvOS has no dark or tinted icons |

- Source layers as separate SVG files (text converted to outlines; PNG only for what SVG cannot express), with no corner mask: the system applies it.
- One `.icon` file can serve iOS, iPadOS, macOS and watchOS. Add it to the Xcode project and set the target's *App Icon* name to the file name without extension. It replaces the `AppIcon` asset catalog, and Xcode generates the images for older OS versions.
- Before calling the icon done, look at it in Icon Composer in Default, Dark and Mono (clear and tinted, light and dark) for each platform it ships to; for tvOS, check the parallax of the stack.
- If you cannot assemble or preview the `.icon` yourself, deliver the layers plus the steps for each appearance, and say that it has not been checked.

## Must never assume

- The platforms: read the targets from the project.
- A look: the design is the user's decision. Use the brand or icon the project already has, or ask.
- That a flat PNG, or only the light version, is enough.
- The internal format of a `.icon` bundle: never write its `icon.json` from memory.
- That watchOS or tvOS can take dark or tinted variants because iOS does: say so if the user asks for them.
