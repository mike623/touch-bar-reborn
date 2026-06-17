# Touch Bar Reborn

A modern native macOS command strip inspired by the MacBook Touch Bar.

The goal is not to depend on Apple's old private Touch Bar simulator internals. The first version is a public-API, Swift-native floating/dockable strip with app-aware actions, text suggestions, snippets, Shortcuts integration, and an experimental developer preview path for `NSTouchBar`-style controls.

## Product Positioning

Touch Bar Reborn gives every Mac a programmable software command strip:

- reshapes itself per app using foreground-app profiles
- avoids Apple private internals and hidden keylogging
- dock it to the top or bottom of the screen
- toggle it from the menu bar or a global shortcut
- show app-specific buttons and suggestions
- run safe first actions such as opening URLs and launching apps
- later: snippets, Shortcuts, shell commands, keyboard shortcuts, and developer preview tooling

## Why this scope

The original Touch Bar simulator apps were useful, but the true system-wide Touch Bar mirror depended on Apple internals that are not stable on modern macOS. This reboot starts with useful public-API behavior, then isolates any private/experimental simulator research behind explicit feature flags.

## Status

Scope repo created. Native Swift skeleton builds as a SwiftPM executable.

## Quick start

```bash
swift build
swift run TouchBarReborn
```

## Docs

- `docs/SCOPE.md` — product scope, goals, non-goals, MVP
- `docs/ARCHITECTURE.md` — proposed native macOS architecture
- `docs/ROADMAP.md` — milestone plan
- `docs/RESEARCH.md` — unknowns and spike checklist

## Support

If this project is useful, support Mike at https://buymeacoffee.com/namike623z

## License

MIT
