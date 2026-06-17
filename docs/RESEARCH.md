# Research Notes and Spike Checklist

## Source inspiration

- `sindresorhus/touch-bar-simulator`: standalone simulator, menu bar toggle, docking, transparency, screenshots. Discontinued because macOS changes broke it.
- `bikkelbroeders/TouchBarDemoApp`: early Sierra-era Mac/iPad demo showing active app Touch Bar. Historical reference only; likely depends on obsolete internals.
- Existing local Panna Cotta autocomplete design: `/Users/mikewong/workspace/panna-cotta/docs/superpowers/specs/2026-06-03-touchbar-autocomplete-design.md`.

## Spike A: floating strip window

Question: Can a borderless AppKit window dock reliably top/bottom and remain across Spaces?

Acceptance:

- strip appears without stealing focus
- can be toggled
- can sit above normal windows without blocking too much UI
- behaves reasonably with multiple displays

## Spike B: app profile detection

Question: Can `NSWorkspace.shared.frontmostApplication` plus notifications switch profiles quickly enough?

Acceptance:

- detects Finder/Safari/Terminal changes
- exposes bundle id and localized app name
- does not require permissions

## Spike C: text insertion

Question: What is the least invasive reliable way to insert accepted suggestions?

Options:

1. pasteboard save/set/Cmd+V/restore
2. CGEvent keyboard typing
3. Accessibility focused element value manipulation

Acceptance:

- works in TextEdit, Safari text field, Terminal, VS Code/Cursor
- documents permission requirements and failures
- does not destroy clipboard contents

## Spike D: dictionary suggestions

Question: Can `NSSpellChecker` or system dictionaries provide useful completions for partial words?

Acceptance:

- partial `hel` returns useful candidates
- fast enough per keystroke
- language behavior understood
- fallback when no candidates

## Spike E: legacy Touch Bar simulator feasibility

Question: Is true active-app Touch Bar mirroring still possible on current macOS?

Rules:

- do not make core app depend on this
- document every private symbol/API touched
- assume not App Store-safe

Acceptance:

- clear yes/no/partial answer
- reproducible minimal probe
- risk statement for distribution
