# Migration Report

Version: 2026.3-1.0.3.16-beta

## Scope

First A-batch vertical slice for the Forge 1.7.10 generator:

- plugin metadata and generator discovery;
- Forge 1.7.10 workspace base;
- plain item definition and template;
- item registry initialization;
- base mod class and `mcmod.info`.

## Known Limitations

- Only the plain item element is available in this batch.
- Advanced item fields are hidden until their 1.7.10 implementations exist.
- Item models are texture-based; JSON and custom Java models are not supported.
- Custom creative tabs are not available yet; items use the Miscellaneous tab.
- Blocks, armor, tools, plants, recipes and procedures are not included.
- Mixin integration is not part of this batch.
- The generated workspace uses RetroFuturaGradle 2.0.6 and Gradle 9.9.2, with
  a Java 8 toolchain for the mod. The first build may need to provision that
  toolchain and download MCP/Forge data through the Foojay and Forge resolvers.

## Verification

- `gradle check jar` passes; the `jar` task synchronizes the archive to the
  MCreator plugins folder and the project QA archive.
- A temporary RFG 1.7.10 workspace resolves and builds with Gradle 9.9.2
  running on Java 25 and a Java 8 toolchain; `reobfJar` produces
  `build/libs/modid-1.0.jar`.
- The generator validator reports one generator, three YAML documents and four
  FreeMarker templates with no errors.
- The FreeMarker render smoke test produces the mod class, item registry,
  item class and `mcmod.info` from a mock workspace model.
- The plugin archive contains `plugin.json` and the `forge-1.7.10` generator
  resources.
- Real MCreator workspace creation and client launch still need to be tested on
  the target machine.

## Next Batch

- Verify item generation in MCreator and in a Forge 1.7.10 client.
- Add creative tabs and blocks.
- Add the remaining A elements only after the item slice is stable.
