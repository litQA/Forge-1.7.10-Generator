# Changelog

## 2026.3-1.0.6.19-beta

### Fixes
- Map MCreator's upper-case step-sound values (`GROUND`, `STONE`, ...) to the
  real 1.7.10 `Block.soundType*` fields, fixing generated blocks that referenced
  the non-existent `Block.GROUND`.

## 2026.3-1.0.5.18-beta

### Fixes
- Cache the creative-tab icon item instead of allocating an `ItemStack` every
  time `getTabIconItem` is called.

## 2026.3-1.0.4.17-beta

### New Content
- Added creative tabs with custom icons and optional search bars.
- Added food item fields: nutrition, saturation, meat and always-edible.
- Added a plain full-cube block with material, texture, hardness, resistance,
  step sound, creative tabs, harvest tool/level, light opacity and unbreakable
  options.
- Added the `tile.<modid>.<registryname>.name` localization key and the
  `en_US.lang` resource name required by 1.7.10.

### Fixes
- Localized items now generate into `assets/<modid>/lang/en_US.lang` instead of
  the lower-case `en_us.lang`, which 1.7.10 does not load.

## 2026.3-1.0.3.16-beta

### Build System
- Synchronized the built `generator-forge-1.7.10.zip` to the MCreator plugins
  folder and the project QA archive after a successful archive build.

## 2026.3-1.0.2.15-beta

### Build System
- Switched the generated 1.7.10 workspace from ForgeGradle 1.2/Gradle 4.4.1
  to RetroFuturaGradle 2.0.6/Gradle 9.9.2.
- The workspace runs Gradle on MCreator's modern JDK while compiling the mod
  with a Java 8 toolchain, detected locally or provisioned by Foojay.

## 2026.3-1.0.1.13-beta

### New Content
- Forge 1.7.10 generator skeleton with a basic item element.
- Template render smoke test for the mod class, item registry, item class and
  `mcmod.info`.

### Fixes
Fixed 1 bug(s).
- Render smoke test could not locate templates because it used the generator
  root instead of the templates directory.
