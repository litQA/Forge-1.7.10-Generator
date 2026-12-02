# Migration Report

Version: 2026.3-1.0.4.17-beta

## Scope

Second A-batch vertical slice for the Forge 1.7.10 generator:

- plugin metadata and generator discovery;
- Forge 1.7.10 workspace base;
- plain item and food item definitions;
- creative tabs with custom icons;
- plain full-cube block definition;
- item, block and tab registration;
- base mod class and `mcmod.info`.

## Known Limitations

- Only the plain item, food item and plain full-cube block are available.
- Advanced item and block fields are hidden until their 1.7.10 implementations
  exist.
- Item and block models are texture-based; JSON and custom Java models are not
  supported.
- Blocks never create a TileEntity, inventory or GUI in this batch.
- Armor, tools, plants, recipes and procedures are not included.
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
- The generator validator reports one generator, nine YAML documents, eleven
  FreeMarker templates and seven template references with no errors.
- The FreeMarker render smoke test produces the mod class, item registry, tab
  registry, block registry, item class, block class and `mcmod.info` from a
  mock workspace model.
- The rendered tab, food item and block classes compile with JDK 8 against the
  real Forge 1.7.10 recompiled Minecraft jar and universal jar.
- The plugin archive contains `plugin.json` and the `forge-1.7.10` generator
  resources.
- Real MCreator workspace creation, client launch and the new block/tab UI
  still need to be tested on the target machine.

## Next Batch

- Verify tab, food item and block generation in MCreator and in a Forge 1.7.10
  client.
- Add basic tools and armor.
- Add basic plants after the block surface is stable.
- Add creative tabs and blocks.
- Add the remaining A elements only after the item slice is stable.
