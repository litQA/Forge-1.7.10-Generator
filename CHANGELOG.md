# Changelog

## 2026.3-1.0.1.14-beta

### Changes
- Kept local release staging details out of distributed plugin documentation
  and source.

## 2026.3-1.0.1.13-beta

### New Content
- Forge 1.7.10 generator skeleton with a basic item element.
- Template render smoke test for the mod class, item registry, item class and
  `mcmod.info`.

### Changes
- Revision counter now reflects the source changes made after revision 1.
- Build metadata reports the source revision in the plugin version.

### Fixes
Fixed 1 bug(s).
- Render smoke test could not locate templates because it used the generator
  root instead of the templates directory.
