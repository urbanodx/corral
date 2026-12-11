# corral: agent rules

Canonical rules for every coding agent in this repo; `CLAUDE.md` imports this file.
Corral: macOS menu-bar app in Swift that tiles Terminal.app windows into a grid and frames the Claude Code sessions that are asking or finished.
PUBLIC open-source repo `github.com/urbanodx/corral` (MIT), branch `pro`; no server or domain: people build it from source and run it on their own Mac (`~/Applications/Corral.app`).
No deploy workflow and no CI on purpose (a self-hosted runner must never serve a public repo; Actions are off): a push to `pro` is the release, tags `v0.3.0` and `v0.4.0` carry no binary.

## Stack and layout

- Swift 5.10+ compiled straight from the `Makefile` with `swiftc` (macOS 13+, Command Line Tools only, no Xcode project, no SwiftPM, no XCTest); bundle id `com.urbanodx.corral`, version in the `Makefile` `VERSION`.
- `Sources/Layout.swift` pure grid math; `TerminalBridge.swift` reads Terminal over AppleScript; `WindowMover.swift` moves windows over Accessibility; `ClaudeMonitor.swift` reads `<config dir>/sessions/<pid>.json` and `ps`; `Sessions.swift`, `Borders.swift`, `HotKeys.swift`, `Screens.swift`; `SelfCheck.swift` restarts a copy that stays busy; `App.swift` holds `@main`, the menu and the wiring.
- `Tests/main.swift` is a small `check()` harness built against every source but `App.swift`; `Resources/Info.plist`; `scripts/make-cert.sh`; `docs/corral.gif` (illustration, made-up sessions); `CHANGELOG.md` with an `Unreleased` section.

## Key commands

- Make: `make build`, `make test`, `make universal` (arm64 + x86_64), `make install` (copies to `~/Applications/Corral.app` and restarts it), `make run`, `make uninstall`, `make cert` (self-signed "Corral Local Signing" identity), `make clean`
- Check: `~/Applications/Corral.app/Contents/MacOS/Corral --print` (dry run), `/usr/bin/log show --last 1d --predicate 'subsystem == "com.urbanodx.corral"'` (in zsh a bare `log` is a builtin)

## Repo rules and traps

- **Public repo, no private notes:** the logbook and status block live in the monorepo at `docs/projects/corral/LOGBOOK.md`, never here; no account names, local paths, monitor setups, real session titles or personal emails in code, tests, docs or commit metadata (author as the GitHub noreply address). Log lines carry window ids and counts only.
- **Terminal traps:** never use Terminal's AppleScript `bounds` or `position` setters (wrong y on a secondary display); Terminal rounds sizes to whole cells, so keep the post-tile overflow check; strip the menu bar from a secondary display's `visibleFrame`.
- **Claude Code files are not an API:** state comes from `sessions/<pid>.json` (`busy`, `shell`, `idle`, `waiting`) with the title glyph as fallback; an update can change them, so keep the README "Unofficial" note true and name the Claude Code version a change was checked with.
- **Shortcuts and signing:** every hotkey is Control+Option (Option alone types characters on European layouts; never bind `⌃⌥Space`); a new bundle id or an ad hoc signature makes macOS drop Accessibility, so keep `make cert` signing and the bundle id.
- **Live verification:** no host to curl: done = `make test` passes, `make install` runs and `--print` plus a real tile show the change; for a README-only change, read the raw file on `pro` (`https://raw.githubusercontent.com/urbanodx/corral/pro/README.md`, `grep -F`).

## House rules

- Global rules: `~/.claude/CLAUDE.md`; monorepo rules and conventions: `../monorepo/AGENTS.md` and `../monorepo/docs/CONVENTIONS.md`.
- Test budget: default no new test unless a silent break costs money, customer data, a wrong send/post/spend, an auth/tenant leak, or a deploy (or one fast pure unit test under 50 ms for recurring parser/regex/taxonomy bugs).
- Formatting and git: zero em dashes or en dashes, zero AI/Claude attribution in commits, include a `Decisions:` block in commits, stage explicit paths (`git commit --only <paths>`) on shared trees, and update `LOGBOOK.md` and its top YAML status block in the same commit when shipping work.
