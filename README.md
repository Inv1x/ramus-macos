# Ramus macOS Swift Rewrite

Native SwiftUI rewrite of the Ramus modelling tool. The classic Java tree lives on `master`; this branch focuses on the macOS-first Swift implementation.

## Repository Layout (current)
- `ramus-macos/` – SwiftUI app target created from the macOS App template (SwiftUI + SwiftData); currently shows placeholder content.
- `ramus-macosTests/`, `ramus-macosUITests/` – default Xcode test bundles, pending real coverage.
- `Packages/RamusDomainKit/` – Swift Package housing the domain layer models, fixtures, XCTests, and the `ramusrsfinspect` CLI (depends on the system `/usr/bin/unzip`).
- `docs/` – planning documents (`legacy-java-functionality.md`, `swift-migration-plan.md`, `migration-progress.md`) and the agent guide.
- `AGENTS.md` – quick-start instructions for future contributors.

Legacy Java assets, build scripts, and packaging remain referenced in documentation but are being replaced incrementally. See `docs/legacy-java-functionality.md` for the full inventory.

## Running Tests & CLI Locally

`swift test` self-configures the fixtures directory, so you can run it straight from the package root:

```bash
cd Packages/RamusDomainKit
swift test
```

The CLI expects a path to an `.rsf` archive. Example:

```bash
swift run ramusrsfinspect Tests/Fixtures/sample1.rsf
```

Example output:

```
File: sample1.rsf
Application: Ramus 2.0.2
Qualifiers: 14
Elements: 132 (named: 0)
Attributes: 55
Top Qualifiers:
  - F_SECTORS: 108 elements
  - F_STREAMS: 11 elements
  - Работы: 9 elements
Attribute Plugins:
  - Core: 38
  - IDEF0: 16
  - Eval: 1
```

The tool shells out to `/usr/bin/unzip`, so ensure it’s available (it ships with macOS).
