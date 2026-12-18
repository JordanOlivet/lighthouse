---
name: lighthouse-front-responsive-layout
description: Use when lighthouse-front text overflows, truncate fails, or a table column is pinned.
category: frontend
---

# lighthouse-front responsive layout

- A flex item does not shrink below its longest word. `break-words` or `truncate` on a text inside it does nothing until every flex item between the flex row and the text carries `min-w-0`: on the project page, both the left group and the `<div>` around the heading. `truncate` set directly on a flex item needs no `min-w-0`.
- Two truncating items in one flex row shrink in proportion to their widths. A name next to a long path loses a pixel and shows an ellipsis ("w…" for `web` at 1024 px), and a long name is cut while the path stays readable. Give the name `sm:shrink-0` and hide the path below `sm` (`hidden sm:inline`): from `sm` up only the path shrinks, on phones only the name truncates.
- The edge of a pinned (`sticky`) table cell: `border-l` is not painted once the table overflows, although its computed width stays 1px. Tailwind's preflight sets `border-collapse: collapse` on tables, and a collapsed border does not travel with a sticky cell. Draw the edge as `shadow-[inset_1px_0_0_0_var(--color-gray-200)]`, with `--color-gray-700` in dark mode. Check it on a screenshot taken with the table scrolled: one pixel column of the edge colour at the left of the cell.
- `MonacoEditor.svelte` does not set `glyphMargin`: the standalone monaco-editor defaults it to false. Setting it to true adds a margin one line height wide, left of the line numbers: the gutter went from 64 to 83 px. Leave it unset unless a feature needs glyphs.
- Phone is `max-width: 639px` in the editor (`compact`), the same limit as Tailwind `sm`. `compact` is read once when the editor mounts, so reload the page after each change of width.
- Prove a layout fix by measurement, not by reading the classes. In headless Chromium, read `getBoundingClientRect()` of the text and of its neighbours (heading and buttons, name and path), and `scrollWidth - clientWidth` of `<main>`: the page scrolls inside `<main>`, so the document itself never overflows. Measure at 390, 820, 1024, 1280, 1440 and 1920 px, with a short project name and a long one (31 characters, no hyphen), before and after each fix.
- The measuring browser is Playwright, installed outside the repository: it is not a dependency of `lighthouse-front`. The protected pages need a session and project data: run a backend, or answer the `/api` calls in the browser. Match those calls with a predicate, `url.pathname.startsWith('/api/')`: the glob `**/api/**` also catches Vite's `/src/lib/api/*.ts` modules, and the page stops loading.
