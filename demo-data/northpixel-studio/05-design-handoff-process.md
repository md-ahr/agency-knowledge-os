# Design Handoff Process

Owner: Design Lead. Last updated: 20 October 2026.

## What design delivers

A complete handoff includes final Figma pages, a component library, color and typography tokens, spacing rules, icon set, and exported images. Every screen must show desktop and mobile states. Interactive elements need hover, focus, disabled, and error states. Empty states and loading states are part of the design, not an afterthought.

## Naming and structure

Figma pages are named Cover, Wireframes, Final Design, Components, and Archive. Frames use the format page-state-device, for example home-default-desktop. Layers must not keep default names like Frame 214. Components use slash naming such as button/primary/large.

## Handoff meeting

The designer walks the developer through the design in a 45-minute handoff call. Open questions are written into the Linear ticket during the call. Development starts only after the project manager marks design as approved. If a screen is missing a mobile state, development of that screen waits.

## Assets

Images are exported at 2x for retina screens. Icons are SVG. Fonts must be licensed for web use, and the license file goes into the project drive. Stock photos need license records with the purchase date and source.

## Design changes after handoff

Small spacing and color fixes are handled directly between designer and developer. Layout changes, new sections, or new pages after client approval are change requests and need project manager approval. Designers update Figma within 2 business days after any approved change so Figma stays the source of truth.
