# Legacy Java Functionality Inventory

Comprehensive reference for the historic Java-based Ramus application (`master` branch). Use this when validating feature parity or deciding whether a capability is in or out of scope for the Swift rewrite.

## Architectural Building Blocks
- **Modular Gradle workspace** – `settings.gradle` wires more than two dozen subprojects into a cohesive build. Each module produces a JAR and registers plugins via `META-INF/services`.
- **Plugin contracts** – `common/src/main/java/com/ramussoft/common` defines the canonical interfaces (`Engine`, `Plugin`, `PluginFactory`, `PluginProvider`), undo/redo journal infrastructure, event APIs, and persistence abstractions. Runtime discovery relies on service descriptors packaged with each module.
- **Persistence model** – `core/src/main/java/com/ramussoft/core/impl/FileIEngineImpl.java` stores project files as ZIP archives with XML payloads and orchestrates plugin-specific tables. `TableToXML`/`XMLToTable` convert between SQL tables and XML nodes.
- **Distribution** – `local-client/build.gradle` assembles a fat JAR (`shadowJar`), builds a macOS `.app` bundle, and produces a DMG with `jpackage`. Packaging scripts also generate Windows installers via IzPack.

## Project File Formats
- **`.rsf` (primary project format)** – ZIP archive of XML table dumps (`data/elements.xml`, `data/attributes.xml`, etc.) produced/consumed by `FileIEngineImpl`. All user-facing open/save flows—including qualifier import/export—use `.rsf` only. Future Swift tooling must treat `.rsf` as the authoritative interchange format.
-   Each table XML contains a `<fields>` section describing column order (`id` indexes, database column names, SQL types) followed by `<data><row>` entries whose `<f id="n">value</f>` nodes map back to fields. Binary columns are hex-encoded. Metadata such as `generate-from-table`, `generate-time`, and the table prefix is written on the root `<table>` element.
-   Non-table content includes `data/application_metadata.xml`, `data/sequences.xml`, branch snapshots, and any plugin-specific persistent tables (written under `data/<plugin>/`). Attachments and binary streams are stored outside the `data/` tree to avoid collision, mirroring the Java engine's extracted stream cache.
- **`.rms` (session cache)** – Temporary ZIP copy created inside the engine (see `FileIEngineImpl.open` and `Runner.recoverySession`). Used solely for crash recovery journaling (`sessionPath/source.rms`); never exposed to users. The Swift rewrite can replace this with a native session mechanism and drop `.rms` compatibility.

## Module Reference
Each module name matches its Gradle project (`:<name>`). Paths are relative to the repo root.

### `:common`
- **Path**: `common/src/main/java/com/ramussoft/common`
- **Summary**: Fundamental abstractions for elements, qualifiers, attributes, metadata, permissions, and plugin lifecycle. Hosts the undo/redo journal (`journal` package), event system, persistent object contracts, logging, and RMI stubs. Every other module depends on these interfaces.

### `:core`
- **Path**: `core/src/main/java/com/ramussoft/core`
- **Summary**: Implements the domain engine (`IEngineImpl`, `FileIEngineImpl`) for manipulating Ramus projects, enforcing integrity, evaluating attributes, and coordinating persistence with the database layer. Provides branching logic, command execution, and infrastructure for project files. The save/load pipeline serialises database tables via `TableToXML` (dumping rows with ordered field metadata) and restores them with `XMLToTable`, so Swift parity must replicate this schema-aware conversion.

### `:database-storage`
- **Path**: `database-storage/src/main/java/com/ramussoft/jdbc`
- **Summary**: Lightweight JDBC helpers (`JDBCTemplate`, callbacks, row mappers) abstracting SQL execution for the engine and server modules. Encapsulates H2-specific quirks.

### `:data-framework-common`
- **Path**: `data-framework-common/src/main/java/com/ramussoft/database`
- **Summary**: Database abstraction API (file, memory, journaled implementations), collators, and common utilities used by core and server components to manage data sources and transactional behaviour.

### `:core-simple-attributes`
- **Path**: `core-simple-attributes/src/main/java/com/ramussoft/core`
- **Summary**: Adds built-in attribute types, history tracking, and evaluation helpers that extend the base engine. Supplies default plugins consumed by the GUI.

### `:idef0-common`
- **Path**: `idef0-common/src/main/java/com/ramussoft/idef0`
- **Summary**: Shared constants, resource loaders, and data structures supporting IDEF0 diagrams (icons, text resources, configuration flags).

### `:idef0-core`
- **Path**: `idef0-core/src/main/java/com/ramussoft/idef0`
- **Summary**: Core IDEF0 modeling logic—diagram layouts, node/connector models, project options, geometry types (`com.dsoft.pb.types`), and serialization helpers.

### `:idef0-report-core`
- **Path**: `idef0-report-core/src/main/java/com/ramussoft/idef0/report`
- **Summary**: Generates IDEF0-specific reports. Provides exporters, query builders, and adapters feeding into the broader reporting subsystem.

### `:project-navigator`
- **Path**: `project-navigator/src/main/java/com/ramussoft/navigator`
- **Summary**: File system/project browser UI logic, preferences, and desktop communication utilities that coordinate project opening and window management.

### `:chart-common`
- **Path**: `chart-common/src/main/java/com/ramussoft/chart`
- **Summary**: Contracts for chart plugins, data sources, XML persistence helpers, and event listener interfaces used by charting features.

### `:chart-core`
- **Path**: `chart-core/src/main/java/com/ramussoft/chart/core`
- **Summary**: Implements chart engines (table, pie, bar) on top of domain data, including persistent models and plugin providers.

### `:chart-gui`
- **Path**: `chart-gui/src/main/java/com/ramussoft/chart/gui`
- **Summary**: Swing UI components for chart creation and editing—dialogs, editors, resource managers, and view panels. Includes localization bundles and GUI plugin registration.

### `:excel-import-export`
- **Path**: `excel-import-export/src/main/java/com/ramussoft/excel`
- **Summary**: Import/export wizards for Excel spreadsheets, mapping rules, and plugin providers that integrate with the engine for data interchange.

### `:print-to-pdf`
- **Path**: `print-to-pdf/src/main/java/print/to/pdf`
- **Summary**: Minimal plugin that renders diagrams/documents to PDF, hooking into the GUI plugin system.

### `:report-common`
- **Path**: `report-common/src/main/java/com/ramussoft/report`
- **Summary**: Swing report views, editors, resource managers, and DocBook exporters. Supplies GUI plugin providers and localized UI for report management.

### `:report-core`
- **Path**: `report-core/src/main/java/com/ramussoft/report`
- **Summary**: Report generation engines (JSSP-based), query evaluators, and plugins that transform project data into DocBook and other formats.

### `:script-framework`
- **Path**: `script-framework/src/main/java/com/ramussoft/script`
- **Summary**: Embeds scripting support (JavaScript, Ruby) with consoles, editors, and GUI plugins, enabling automation and extension inside the application.

### `:gui-framework-common`
- **Path**: `gui-framework-common/src/main/java/com/ramussoft/gui/common`
- **Summary**: Base Swing infrastructure—resource managers, splash screens, action/event abstractions, undo frameworks, and preference management shared across GUIs.

### `:gui-framework-core`
- **Path**: `gui-framework-core/src/main/java/com/ramussoft/gui`
- **Summary**: Higher-level GUI components, docking integration (`docking-frames`), help system wiring (`javax.help`), and factories that assemble the full desktop shell.

### `:gui-qualifier`
- **Path**: `gui-qualifier/src/main/java/com/ramussoft/gui`
- **Summary**: Qualifier-specific editors, spell-check integration, branch/attribute management dialogs, and importers extending the GUI framework.

### `:local-client`
- **Path**: `local-client/src/main/java/com/ramussoft/local`
- **Summary**: Desktop entry point (`Main`, `Runner`), single-instance management, macOS-specific behaviours, and Gradle packaging tasks for macOS distribution.

### `:client`
- **Path**: `client/src/main/java/com/ramussoft/client`
- **Summary**: Swing client capable of remote operation—network connection handling, admin panels, and client-side plugin registration.

### `:light-server`
- **Path**: `light-server/src/main/java/com/ramussoft/light/server`
- **Summary**: Lightweight deployment wrapper around the main server components for simplified installations.

### `:net-common`
- **Path**: `net-common/src/main/java/com/ramussoft/net`
- **Summary**: Shared network models (user/group metadata, logging), transport abstractions for TCP/Internet deployments, and the invocation framework used by both client and server.

### `:server`
- **Path**: `server/src/main/java/com/ramussoft/server`
- **Summary**: Main multi-user server implementation—connection factories, TCP services, engine wrappers, import/export utilities, SQL initialization scripts, and access rule enforcement.

### `:web-service`
- **Path**: `web-service/src/main/java/com/ramussoft`
- **Summary**: Servlet/JNLP delivery layer providing HTTP access, backup endpoints, and RMI/TCP bridge servlets for launching clients over the web. Includes JNLP descriptors and localization resources.

### `:ramus-core-demo`
- **Path**: `ramus-core-demo/src/main`
- **Summary**: Sample data and demonstration plugins that exercise the engine for testing and showcase purposes.

### `:startup`
- **Path**: `startup/src/main/java/com/ramussoft`
- **Summary**: Command-line launchers and packaging utilities (pack200) used by installers and legacy distribution scripts.

## Supporting Assets
- **Localization** – Numerous `*.properties` files provide multi-language support (English, Russian, Ukrainian, German) across GUI modules.
- **Service descriptors** – `META-INF/services/com.ramussoft.common.PluginProvider`, `...GUIPluginProvider`, etc., enable runtime discovery of plugins implemented in each module.
- **Packaging artifacts** – Icon sets, IzPack configuration, and Gradle scripts automate creation of installers and macOS bundles.

## Usage Guidelines
- Treat this inventory as canonical when evaluating scope. Annotate modules here if you decide to deprecate functionality instead of deleting entries.
- When porting a feature, document the Swift equivalent (or planned alternative) either in this file or in the migration tracker to keep the historical record intact.
