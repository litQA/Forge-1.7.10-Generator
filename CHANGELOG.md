# Changelog

## 2026.3-1.0.2.1-beta

### Fixes
Fixed 1 bug(s).
- 1.7.10 workspaces now fetch the Minecraft client, server, version metadata,
  and asset index from Mojang's current URLs instead of the retired S3
  endpoints.

## 2026.3-1.0.1.13-beta

### New Content
- Forge 1.7.10 generator skeleton with a basic item element.
- Template render smoke test for the mod class, item registry, item class and
  `mcmod.info`.

### Fixes
Fixed 1 bug(s).
- Render smoke test could not locate templates because it used the generator
  root instead of the templates directory.
