# Claude Code Brainstorm Roundtrip

Date: 2026-06-17

Prompt: ask Claude Code to read the repo scope and brainstorm product scope, MVP cuts, risks, technical architecture, first implementation tickets, and open questions. Claude Code did not edit files; Hermes folded the actionable scope changes into the repo docs.

## Strongest product angle

The Touch Bar nostalgia is the hook, but the durable value is a per-app programmable command strip that needs zero private APIs. Lead with that, not with mirroring.

Sharpest wedge: app-aware action strip that switches on foreground app. That is the thing a global hotkey launcher and a static dock cannot do as directly. Context-switching profiles tied to `NSWorkspace` frontmost app is the differentiator and is permission-free.

Autocomplete is useful, but riskier because it touches Accessibility, insertion, and privacy. Treat it as v0.2 polish/research, not the v0.1 pitch.

One-line positioning:

> A command strip that reshapes itself per app — no Apple internals, no keylogging.

## MVP cuts

Cut from v0.1:

- Shell command action: security surface and warnings make it too risky for MVP.
- Dictionary/spell correction spike: research, not product-critical path.
- Global text insertion: avoid Accessibility permission story in v0.1.
- All-Spaces/multi-display perfection: best-effort only.
- SwiftUI settings editor: use Application Support JSON + Reveal Config + Reload first.

Tight v0.1:

- menu bar toggle
- global hotkey
- floating strip
- JSON-driven buttons
- permission-free actions: open URL and launch app
- profile switching by bundle id
- optional snippet display without global insertion

## Autocomplete approach

Ladder the feature:

1. Static fallback phrase chips: zero permission, zero risk.
2. Clipboard paste insertion spike: save clipboard, set text, synthesize Cmd+V, restore carefully.
3. NSSpellChecker completions: public API, but needs current word context, which triggers a permission/privacy cliff.
4. Developer SDK/local IPC: long-term reliable approach where cooperating apps publish suggestions directly.

Key boundary:

- Displaying configured suggestions requires no Accessibility.
- Reading typed context or injecting keystrokes requires explicit permission and user education.

## macOS technical risks

- Strip window focus behavior is the first gating spike.
- Global hotkey should use Carbon `RegisterEventHotKey` first to avoid Accessibility in MVP.
- Keyboard-shortcut action likely needs Accessibility; drop from v0.1 unless permission UX is accepted.
- Synthesized Cmd+V varies by app and risks clipboard clobbering.
- Sandbox/App Store compatibility is uncertain; direct notarized distribution is the likely first path.
- Multi-display, notch, Stage Manager, and all-Spaces behavior need later testing.
- Swift 6 strict concurrency requires clear `@MainActor` boundaries.
- Legacy system Touch Bar mirroring should be assumed dead unless a time-boxed spike proves otherwise.

## First implementation tickets

1. Menu bar agent + non-activating floating panel.
2. JSON config model + loader in Application Support.
3. Render buttons from config + `ActionExecutor` for `openURL` and `launchApp`.
4. Profile switching via `NSWorkspace.didActivateApplicationNotification`.
5. Global hotkey toggle using Carbon `RegisterEventHotKey`.

Ticket 6: snippet paste / insertion spike, after the core strip is real.

## Open questions

- Does keyboardShortcut belong in v0.1, or should it wait because it pulls in Accessibility?
- App name and bundle id?
- Minimum macOS target?
- Direct notarized distribution or future Mac App Store target?
- Hotkey conflict handling?
- Clipboard restore timing and data-loss prevention?
- Is legacy Touch Bar mirroring worth any time-boxed research?
