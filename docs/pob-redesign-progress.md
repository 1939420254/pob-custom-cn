# PoB Redesign Progress

## Design Read

Reading this as a redesign of a dense desktop build-planning tool for power users, with a modern devtool and productivity language, leaning toward a restrained dark utility interface instead of a marketing-page visual.

## Design Dials

- DESIGN_VARIANCE: 4
- MOTION_INTENSITY: 2
- VISUAL_DENSITY: 8

Reason: PoB is a cockpit-style planning tool. The redesign should improve hierarchy, contrast, spacing, and confidence without hiding controls or adding decorative motion.

## Audit

- Current Build List is a centered 900px table with a flat toolbar above it.
- Search, sort, and primary actions are functional but visually similar.
- The page has little hierarchy: title, status, selected build detail, and content region all compete at the same weight.
- The existing list behavior is valuable and should be preserved: keyboard navigation, double-click open, drag to folders, copy, cut, delete, rename, and search.
- The existing dark palette is useful, but it relies on pure black panels and high-contrast outlines that feel dated.

## First Pass Scope

- Redesign only the Build List landing surface.
- Preserve all actions and shortcuts.
- Keep the build list as a dense utility table.
- Add a page frame with a header area, status summary, selected build preview, and wider responsive layout.
- Add clearer row labels for folders and character metadata.

## Completed

- Added responsive workspace width for the Build List page.
- Added a modern dark page frame around the list.
- Added a header with page title, summary copy, build count, and folder count.
- Added a selected-build preview panel.
- Moved action buttons, search, and sort into a unified top control row.
- Increased Build List row height from 20px to 24px.
- Added list column labels: Build and Character.
- Added an empty state message for filtered or empty build folders.
- Changed folder rows from `>> name` to `[Folder] name`.

## Verification

- `git diff --check` passes.
- Startup smoke test passed: `runtime/Path{space}of{space}Building.exe` stayed alive for 12 seconds after loading from the source checkout.
- Visual review is still pending because the smoke test ran hidden.

## Open Items

- Verify the layout visually in the running desktop app.
- Decide whether to redesign global ButtonControl and DropDownControl or keep this first pass page-scoped.
- Add Chinese strings to translation CSV after the UI text stabilizes.
- Consider a second pass for the main Build page tabs after this page feels right.

## Pre-Flight Notes

- Theme lock: dark utility interface.
- Accent lock: one blue accent used for the page frame and folder label.
- Shape lock: sharp rectangular PoB-native controls, no mixed rounded system.
- Motion: static by design, with existing hover and active states only.
- Scope guard: no changes to build files, parser logic, calculation logic, or save behavior.
