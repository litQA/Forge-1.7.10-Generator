# Minecraft Forge 1.7.10 Generator

MCreator 2026.3 generator for Minecraft 1.7.10 and Forge 10.13.4.1614.

## Current scope

This is the first A-batch vertical slice. It provides:

- a loadable generator plugin;
- a Forge 1.7.10 workspace base with ForgeGradle 1.2;
- the plain item element, including texture, stack size, durability, rarity and
  enchantability;
- item registration and the base mod class.

Blocks, tabs, armor, tools, plants and procedures are intentionally not part of
this batch yet. Their definitions will be added after the item slice has been
tested in a real MCreator installation.

## Build

The plugin project uses Java 25 and Gradle 9.9.2. The generated workspace uses
Java 8 and Gradle 4.4.1, matching the generator data table.

```text
.\gradlew.bat check jar
```

The archive is written to `build/dist/generator-forge-1.7.10.zip`.

## Install

Copy the archive into the MCreator `plugins` directory and restart MCreator.
Create a new workspace with the Forge 1.7.10 generator.

## Documentation

The feasibility study and support matrix are kept outside this source tree in
the workspace-level `dsh_docs` directory.
