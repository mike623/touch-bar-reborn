# Scope: Touch Bar Reborn

## One-liner

A native macOS floating command strip inspired by Touch Bar, focused on app-aware actions and typing suggestions rather than brittle private system mirroring.

## Target users

1. Mac desktop users who miss the Touch Bar command surface.
2. Developers who want a quick visual/action strip for workflows.
3. Power users who want app-specific shortcuts, snippets, and automation buttons.
4. Optional later: developers who still implement `NSTouchBar` and want preview/debug tooling.

## Core principles

- Native macOS first: Swift 6, SwiftUI for settings, AppKit for window behavior.
- Public APIs first: private API experiments must be isolated and optional.
- Privacy first: no hidden keylogging; text suggestion features require explicit permissions and clear local/cloud boundaries.
- Useful without private APIs: command strip, snippets, Shortcuts, and app profiles must work even if legacy Touch Bar mirroring never does.
- Fast and low-friction: menu bar toggle, global shortcut, docked strip.

## MVP: v0.1

### Must have

- Menu bar app with show/hide toggle.
- Borderless floating strip window.
- Dock top/bottom preference.
- All-Spaces/stationary behavior where macOS allows it.
- Configurable buttons in a local JSON file.
- Action types:
  - open URL
  - launch app by bundle identifier
  - run keyboard shortcut
  - paste snippet
  - run shell command, with user opt-in warning
- App profile matching by foreground app bundle id.
- Basic text suggestion strip:
  - manual snippets/fallback phrases
  - dictionary/spell correction spike
  - explicit Accessibility permission explanation before any global text insertion

### Nice to have

- SwiftUI settings window.
- Shortcuts.app action runner.
- Emoji suggestions.
- Clipboard history suggestions.
- Import/export config.

## Non-goals for MVP

- Exact clone of Apple's system Touch Bar.
- App Store distribution guarantee.
- iPad companion app.
- Private API dependency.
- AI/cloud suggestions by default.
- Reading arbitrary text from every app silently.

## Autocomplete / dictionary scope

The native Touch Bar's typing suggestions were integrated deeply into Apple's text system. Recreating that exactly is not a safe MVP promise.

MVP autocomplete should be framed as a modern suggestion engine:

1. Always-available fallback phrases/snippets.
2. Public dictionary/spell suggestions where possible.
3. Accessibility-assisted insertion only after explicit permission.
4. Future developer SDK so cooperating apps can publish reliable suggestions.

## Experimental legacy simulator scope

Create a separate research track for whether modern macOS exposes any usable Touch Bar simulator surfaces. If it requires private APIs, it must be:

- off by default
- clearly labelled experimental
- excluded from App Store positioning
- separated from the core command-strip architecture

## Success criteria for v0.1

- User can run the app locally.
- User can toggle a strip from the menu bar.
- Strip can execute at least URL/app/snippet/keyboard actions.
- Strip can switch profiles based on foreground app.
- Project has documented risks and an obvious path to v0.2.
