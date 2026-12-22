# Changelog

All notable changes to nib are documented here, following Keep a Changelog.

## [0.2.2] - 2026-12-22

### Changed

- `install.sh` downloads public releases with curl and can be piped into bash; the GitHub CLI is no longer needed.

### Fixed

- Editing or moving text at 150% display scaling could leave stray pixels in the source editor.

## [0.2.1] - 2026-10-17

### Added

- Reading view highlights fenced code in the same languages and scheme colours as the source view.

## [0.2.0] - 2026-10-17

### Added

- Source view highlights fenced code in the language its fence names (Rust, Python, TypeScript, shell and about 30 more); unnamed or unknown fences keep one colour.

## [0.1.0] - 2026-10-16

### Added

- GTK 4 Markdown editor with GtkSourceView vim modes and a keyboard-driven files column.
- Wikilinks, Markdown links, backlinks, tags, outline and fuzzy completion.
- Quick switcher, command palette and streamed full-text vault search.
- Source, reading and split views with local images, note embeds, callouts and tasks.
- Daily notes, templates, pasted screenshots, file attachments, tabs and sessions.
- Atomic, format-preserving saves, external-change protection and XDG trash.
- Executable attachment refusal, URL scheme restrictions and development confinement.
- Authenticated release installer, local installer, desktop integration and manual.

### Fixed

- Preserve unsaved buffers during navigation, failed saves, closing and tab-limit eviction.
- Check disk snapshots before autosave, including task toggles in reading view.
- Apply rename rewrites only after a successful move and use its actual conflict destination.
- Generate relative links and attachment paths that resolve to the selected file.
- Restore session cursor columns and honor the error/off logging levels.
- Generate integration fixtures and validate documentation/installers in release builds.

### Known limitations

- GtkSourceView vim does not support :map or gf; substitution is unreliable in 5.20.
- GPU initialization exceeds the workstation startup target; Thinkpad GUI measurements are deferred by owner decision; backend measurements pass.
- Large reading views show their first portion immediately and complete in idle slices.
- Release archives support Linux x86_64; ARM users build from source.
