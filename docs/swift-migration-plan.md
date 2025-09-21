# Swift Migration Plan & Technology Stack

This document pairs the long-term migration roadmap with concrete technology choices for the new macOS-native Ramus application.

## Platform Assumptions
- Target **macOS 14 (Sonoma) and newer**, enabling the latest AppKit + SwiftUI APIs without legacy compatibility shims.
- Distribute as a notarized `.app` + DMG, with optional Mac App Store packaging once the product stabilizes.
- Optimize for **Apple Silicon** first; maintain x86_64 builds only if user demand justifies the overhead.

## Technology Stack
- **Language & Tooling**: Swift 5.9+, Swift Package Manager for modularization, Xcode 15 toolchain, SwiftLint/SwiftFormat for style enforcement, and Tuist (optional) if workspace orchestration becomes complex.
- **UI Layer**: AppKit document architecture for window/document lifecycle combined with SwiftUI views for inspectors, toolbars, and property editors. Use Combine (or the new Observation framework) for reactive bindings.
- **Rendering**: CoreGraphics for deterministic vector output with the option to accelerate via Metal-backed layer renderers if profiling shows benefit on large diagrams.
- **Persistence**:
  - Primary focus on decoding/encoding `.rsf` archives using ZIPFoundation plus Codable-based XML parsing.
  - Eliminate legacy `.rms` session copies by replacing them with a Swift-native autosave/recovery strategy.
  - Design the forward-looking native store with SwiftData (fallback to Core Data) for sandbox-friendly persistence.
- **Undo/Redo**: NSUndoManager integrated with a custom command stack that mirrors the Java journaling semantics.
- **Scripting/Automation**: Swift plugins architecture with embedded JavaScriptCore; evaluate exposing Shortcuts/App Intents once core features stabilize.
- **Testing**: XCTest for unit/integration tests, snapshot testing for diagram rendering, and CLI diff tools to compare serialized outputs against Java exports.
- **Distribution**: SwiftPM workspace, Fastlane (optional) for signing/notarization automation, Sparkle for non-App-Store updates.

## Workspace Layout (current)
- `ramus-macos/` – SwiftUI app scaffold generated from the macOS App template (SwiftUI interface + SwiftData).
- `Packages/RamusDomainKit/` – Swift Package containing the embryonic domain models (`RamusProject`, `Qualifier`, `Element`, etc.) and XCTest-based unit tests.
- `Packages/RamusDomainKit/Sources/RamusRSFInspect/` – executable CLI target (`ramusrsfinspect`) for inspecting `.rsf` archives using the shared domain-layer code.
- `ramus-macos(Tests|UITests)/` – default Xcode test bundles ready to host UI harnesses once the app layer evolves.

## Migration Phases
1. **Domain Foundation**
   - Port core concepts (elements, qualifiers, attributes, journal commands) into `RamusDomainKit` Swift package (initial scaffolding in place).
   - Build parity tests driven by fixtures exported from the Java engine (current unit tests only verify model bootstrapping).
2. **RSF Compatibility**
   - Implement `.rsf` reader/writer capable of loading files like ones available in Packages/RamusDomainKit/Tests/Fixtures.
   - Validate schema coverage (elements, qualifiers, attributes, preferences) and expose a Swift CLI inspector (currently reports element distribution and attribute plugin breakdown).
3. **Session & Autosave**
   - Replace the Java-era `.rms` session copy with a Swift-native autosave/recovery mechanism (e.g., new autosave bundles or Core Data checkpoints).
4. **Diagram Engine**
   - Port IDEF0, chart, and project navigator layout logic into `RamusDiagramKit`; confirm correctness with golden fixtures.
   - Prototype CoreGraphics rendering pipeline and performance benchmarks.
5. **Application Shell**
   - Build the document-based macOS app integrating domain + persistence layers.
   - Implement window management, inspectors, undo/redo, localization, and first-run onboarding.
6. **Integrations & Extensions**
   - Rebuild PDF/Excel export, scripting consoles, and decide on multi-user/network sync (defer or redesign).
   - Deliver automation hooks and plugin story for third parties.
7. **Hardening & Release**
   - Performance tuning, crash recovery, telemetry, signing/notarization workflows, documentation, and support handoff.

## Milestone Criteria
- **M1**: Domain layer loads `.rsf` files and outputs structured summaries via CLI.
- **M2**: Diagram engine renders `.rsf` content in the macOS app (read-only).
- **M3**: Full edit/save workflow in the new native store, with export to PDF and RSF.
- **M4**: Optional features (scripting, networking, migration tooling) either delivered or explicitly deferred with mitigation.

## Risks & Mitigations
- **Data fidelity across RSF/native format** – Maintain regression fixtures and dual-save strategy until Swift writer proves stable.
- **Performance of large diagrams** – Profile early; switch to Metal-backed rendering if CoreGraphics shows bottlenecks.
- **Scope creep** – Anchor work to this plan and the guardrails in `docs/migration-progress.md`; update both when strategy shifts.

## References
- Historical feature inventory: `docs/legacy-java-functionality.md`
- Active status log: `docs/migration-progress.md`
- Contributor checklist: `AGENTS.md`
