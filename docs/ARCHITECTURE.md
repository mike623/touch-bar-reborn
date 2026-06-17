# Architecture

## Stack

- Swift 6+
- SwiftUI: settings, onboarding, profile editor
- AppKit: menu bar item, floating borderless window, window levels/spaces behavior
- Combine/Observation: state updates
- ServiceManagement: launch at login
- NSWorkspace: foreground app detection
- Accessibility API: optional focused-element inspection and text insertion
- App Intents / Shortcuts integration: later milestone

## Modules

```text
TouchBarReborn
  AppMain
  MenuBar
  StripWindow
  Profiles
  Actions
  Suggestions
  Permissions
  Settings
  ExperimentalTouchBarPreview
```

## Runtime shape

```text
NSStatusItem
   │
   ├── toggles StripWindowController
   ├── opens SettingsWindow
   └── exposes quick actions

NSWorkspace foreground-app notifications
   │
   ▼
ProfileResolver(bundleIdentifier)
   │
   ▼
StripViewModel
   │
   ├── Action buttons
   └── Suggestion chips

User taps chip/button
   │
   ▼
ActionExecutor
   ├── URLAction
   ├── LaunchAppAction
   ├── KeyboardShortcutAction
   ├── PasteSnippetAction
   ├── ShellCommandAction
   └── ShortcutAction
```

## Permissions

### Accessibility

Needed for:

- global keyboard shortcut fallback if not using event monitor APIs
- focused text element inspection
- simulated keystroke/text insertion

Rules:

- never request on first launch without context
- gate features individually
- show status in settings
- prefer pasteboard restore when using paste-based insertion

### Automation / Apple Events

Needed only for AppleScript/JXA or controlling other apps. Keep separate from Accessibility.

## Configuration model

Initial config can be JSON in Application Support:

```json
{
  "profiles": [
    {
      "id": "global",
      "name": "Global",
      "match": { "bundleIds": ["*"] },
      "buttons": [
        { "title": "Docs", "action": { "type": "openURL", "url": "https://developer.apple.com/documentation/appkit/nstouchbar" } },
        { "title": "Thanks", "action": { "type": "pasteText", "text": "Thanks!" } }
      ],
      "suggestions": {
        "fallbackPhrases": ["Thanks", "On my way", "👍"]
      }
    }
  ]
}
```

## Suggestion engine

Backends should be composable:

1. Static snippets/fallback phrases.
2. NSSpellChecker/dictionary completions spike.
3. Clipboard/recent snippets.
4. App-specific command suggestions.
5. Optional local LLM or external provider later, never default.
6. Developer SDK/WebSocket for cooperating apps to publish suggestions.

## Private API boundary

Any legacy Touch Bar simulator research must live outside core app modules. Suggested boundary:

```text
ExperimentalTouchBarPreview/
  LegacyTouchBarProbe.swift
  README-private-api-notes.md
```

Core app must build and remain useful with this module removed.
