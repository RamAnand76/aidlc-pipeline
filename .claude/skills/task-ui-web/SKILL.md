---
name: task-ui-web
description: Use for web UI tasks (pages, components, styling). Builds from design tokens with real copy, accessible and responsive, no generic AI look.
---

# Web UI task

Read first: this file. Then, only if needed, one of:
- `.agents/skills/_later/vendor/anthropics/frontend-design/SKILL.md` for visual direction
- `.agents/skills/_later/vendor/wesleyegberto/wcag-audit-patterns/SKILL.md` for accessibility checks
- NEW pages or sites only: `.agents/skills/_later/vendor/hallmark/hallmark/SKILL.md` (stronger anti-slop; its theme preview images were removed, so skip the 'look at the .jpg' step). Never on an existing design.
- `.agents/skills/_later/vendor/vercel/web-design-guidelines/SKILL.md` to audit the result; `vercel/react-best-practices` for React/Next code.

## Before coding
1. Find the existing components, tokens and layout in the repo. Reuse them. Do not add a UI library.
2. If there is no token file, create `design-tokens` (colors, type scale, spacing, radius) first and use only those values.
3. Get real copy from SPEC.md. If it is missing, write QUESTIONS.md. Never invent marketing text or use lorem ipsum.

## Build rules
- Mobile-first, then wider breakpoints. No fixed widths for text containers.
- Semantic HTML first (button, nav, main, label). One h1 per page.
- Every interactive element: visible focus, keyboard reachable, 44px minimum touch target.
- Contrast at least 4.5:1 for body text. Never use color alone to carry meaning.
- Images have alt text or are marked decorative. Forms have labels and error text.
- Loading, empty and error states exist for every data view.

## Avoid the generic look
- No stock hero plus three icon cards by default. Layout follows the content.
- No eyebrow label above every heading, no gradient blobs, no emoji as icons.
- Pick one type pairing and one accent color on purpose, and write the choice in DECISIONS.

## Done
- Gates pass, including slop-check.
- State in aidlc-state.md which tokens and components were reused.
- Suggest a screenshot check at 375px and 1280px for the human reviewer.
