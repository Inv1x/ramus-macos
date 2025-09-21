# macOS Swift Migration Tracker

This log keeps the Swift rewrite aligned with the legacy feature set and makes explicit decisions about scope, priorities, and guardrails.

## Objective
Deliver a native macOS application that preserves critical Ramus capabilities while modernizing the UX, persistence, and distribution pipeline.

## Current Focus (Sprint 0)
- Understand the full Java feature surface before committing to Swift designs.
- Establish documentation and planning scaffolding for incremental migration.

## Completed
- Legacy feature inventory captured in `docs/legacy-java-functionality.md`.
- Roadmap and technology stack formalized in `docs/swift-migration-plan.md`.
- Confirmed `.rsf` archives are ZIP + XML dumps (sample: available in Packages/RamusDomainKit/Tests/Fixtures) and documented formats in the inventory.
- Decided to drop `.rms` support in the Swift app; only `.rsf` compatibility carries forward.
- Created the SwiftUI app scaffold in `ramus-macos/` along with test bundles.
- Bootstrapped the `Packages/RamusDomainKit` Swift package with initial domain models and XCTest coverage.
- Linked `RamusDomainKit` into the macOS app target and exercised it from `ContentView`.
- Added `RAMUS_FIXTURE_DIR` environment variable to the shared XCTest plan to standardize fixture discovery.
- Seeded `Packages/RamusDomainKit/Tests/Fixtures` with legacy `.rsf` samples.
- Migrated legacy macOS icon assets into `ramus-macos/Assets.xcassets/AppIcon.appiconset`.
- Implemented the `ramusrsfinspect` CLI for quick `.rsf` inspection backed by the shared parser.
- Parser tests now auto-configure their fixture directory, simplifying `swift test` usage.
- Enhanced `ramusrsfinspect` to report top qualifiers, named element counts, and attribute plugin breakdowns.
- Documented the Java-side XML pipeline (`TableToXML`/`XMLToTable`, `FileIEngineImpl.saveToFile`) to guide future Swift readers/writers of `.rsf` archives.

## In Flight
- Model core domain concepts (elements, qualifiers, journal) for Swift packages.
- Flesh out domain models inside `RamusDomainKit` and map them to the XML schema.
- Design the `.rsf` parsing pipeline and data mapping strategy.

## Up Next
1. Expand RSF parsing beyond summary counts (hydrate models, validate against fixtures).
2. Map Java plugin categories to Swift module boundaries (domain, UI, integrations).
3. Design the replacement autosave/session mechanism to supersede `.rms` copies.

## Guardrails
- **Do** reuse the feature inventory before taking on new work or pruning scope.
- **Do** record architectural and scope decisions here for future agents.
- **Do not** begin UI porting until the domain and persistence models are validated in Swift.
- **Do not** delete Java references from the inventory; annotate deprecations instead.

## Open Questions
- Which reporting/DocBook features remain critical for macOS-only usage?
- Is multi-user/networked collaboration still a requirement, or can it become a later phase?
- Should scripting (JavaScript/Ruby) ship in v1 or be deferred?

## References
- Legacy functionality breakdown: `docs/legacy-java-functionality.md`.
- Long-term plan & tech stack: `docs/swift-migration-plan.md`.
- Contributor checklist: `AGENTS.md`.
