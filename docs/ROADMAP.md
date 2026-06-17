# Roadmap

## Milestone 0: repo and feasibility baseline

- [x] Create repo skeleton.
- [x] Add product scope.
- [x] Add native SwiftPM build skeleton.
- [ ] Confirm minimal app launches on target macOS.
- [ ] Decide app name/bundle id.

## Milestone 1: permission-free native strip MVP

- [ ] Menu bar app.
- [ ] Borderless non-activating strip window.
- [ ] Top/bottom dock positioning on the main display.
- [ ] Toggle from menu bar.
- [ ] Global hotkey via Carbon `RegisterEventHotKey`.
- [ ] Static JSON config in Application Support.
- [ ] Reveal Config in Finder menu item.
- [ ] Reload Config menu item.
- [ ] Render buttons from config.
- [ ] Execute permission-free actions:
  - [ ] open URL
  - [ ] launch app by bundle identifier
- [ ] Switch profiles by foreground app bundle id.

Deferred out of this milestone: shell commands, keyboard-shortcut injection, global text insertion, dictionary autocomplete, and full settings UI.

Verification:

```bash
swift build
swift test
swift run TouchBarReborn
```

## Milestone 2: app-aware profiles

- [ ] Track foreground app via `NSWorkspace`.
- [ ] Match bundle id to profile.
- [ ] Switch strip content live.
- [ ] Add default profiles for Finder, Safari, Terminal, VS Code/Cursor, Obsidian.

## Milestone 3: suggestions and autocomplete

- [ ] Fallback phrase chips.
- [ ] Snippet insertion.
- [ ] Accessibility permission UX.
- [ ] Focused text insertion spike.
- [ ] NSSpellChecker/dictionary completion spike.
- [ ] Emoji suggestions.

## Milestone 4: settings UI

- [ ] SwiftUI settings window.
- [ ] Profile editor.
- [ ] Button/action editor.
- [ ] Permission status panel.
- [ ] Import/export config.

## Milestone 5: automation integrations

- [ ] Shortcuts.app runner.
- [ ] Shell command actions with warnings.
- [ ] AppleScript/JXA action type.
- [ ] Clipboard history provider.

## Milestone 6: developer preview / SDK

- [ ] Define local IPC protocol for apps to publish strip controls.
- [ ] Example host app.
- [ ] Optional `NSTouchBar`-style model adapter.

## Milestone 7: experimental legacy simulator research

- [ ] Audit old repos for private API usage.
- [ ] Check modern macOS behavior.
- [ ] Document whether true active-app Touch Bar mirroring is feasible.
- [ ] Keep behind feature flag if pursued.
