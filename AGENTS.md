# Agents Guide

This repository is being rebuilt as a native macOS Swift app. Use this file to orient yourself before making changes.

## Always Do First
1. Read `docs/legacy-java-functionality.md` to understand the legacy feature set you are replacing (note that `.rsf` is the only project format we carry forward; `.rms` was just a Java session cache).
2. Review `docs/migration-progress.md` for current priorities, guardrails, and open questions.
3. Consult `docs/swift-migration-plan.md` for the long-term roadmap, technology stack decisions, and current workspace layout.
4. Familiarise yourself with the SwiftUI target in `ramus-macos/` (icons, SwiftData scaffold) and the Swift Package(s) under `Packages/` (currently `RamusDomainKit`).
5. Read `README.md` for the latest repository layout snapshot.
6. Update all relevant docs when you learn something new or adjust scope.

## When Working
- Mirror domain terminology from the inventory unless you intentionally rename it—add the mapping to the inventory doc when you do.
- Treat `.rsf` compatibility as the primary persistence milestone; log any findings or blockers in the tracker.
- Keep the Swift Package(s) building with `swift test`—the fixture path auto-configures during the test setUp, so no manual env vars are needed.
- Use the `ramusrsfinspect` CLI to sanity-check fixtures and new RSF exports—the output now includes element distribution per qualifier and attribute plugin breakdown.
- Lean on the legacy serializers (`FileIEngineImpl`, `TableToXML`, `XMLToTable`) when implementing Swift readers/writers—the new parser should preserve their field ordering, type handling, and branch/persistent table nuances.
- Log decisions, risks, and upcoming work in `docs/migration-progress.md` so future agents know what to tackle next.
- If you create new planning docs, reference them here so the chain of context remains intact.
- Preserve historical knowledge: annotate deprecated Java features instead of deleting them from the inventory until the Swift replacement ships.

## Deliverables Checklist
Before you finish a task:
- Confirm the work aligns with the guardrails in `docs/migration-progress.md`.
- Append any new insights about legacy behaviour or Swift gaps to the appropriate doc.
- Note outstanding follow-ups in the **Up Next** or **Open Questions** sections.

Keep this file synchronized with the other docs—future agents rely on this loop to stay aligned.
