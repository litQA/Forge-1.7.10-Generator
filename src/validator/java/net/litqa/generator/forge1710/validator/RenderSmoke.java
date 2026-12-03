package net.litqa.generator.forge1710.validator;

import freemarker.template.Configuration;
import freemarker.template.DefaultObjectWrapperBuilder;
import freemarker.template.Template;

import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Renders the shipped templates with a small mock model.
 *
 * <p>This is not a substitute for a real MCreator workspace. It catches
 * FreeMarker data-model mistakes that a syntax-only validator cannot see, such
 * as a missing field or a method that is not exposed by the model wrapper.</p>
 */
public final class RenderSmoke {

    private RenderSmoke() {
    }

    public static void main(String[] args) throws Exception {
        Path templates = Path.of(args[0]);
        Path output = Path.of(args[1]);

        Configuration configuration = new Configuration(Configuration.VERSION_2_3_35);
        configuration.setDirectoryForTemplateLoading(templates.toFile());
        configuration.setDefaultEncoding(StandardCharsets.UTF_8.name());
        configuration.setObjectWrapper(
                new DefaultObjectWrapperBuilder(Configuration.VERSION_2_3_35).build());

        Map<String, Object> root = new HashMap<>();
        root.put("package", "com.example.test");
        root.put("modid", "testmod");
        root.put("JavaModName", "TestMod");
        root.put("name", "Ruby");
        root.put("registryname", "ruby");
        root.put("settings", new Settings());
        root.put("JavaConventions", new JavaConventions());

        Map<String, Object> data = new HashMap<>();
        data.put("rarity", "UNCOMMON");
        data.put("stackSize", 16);
        data.put("damageCount", 0);
        data.put("enchantability", 10);
        data.put("isFood", true);
        data.put("nutritionalValue", 4);
        data.put("saturation", 0.6);
        data.put("isMeat", false);
        data.put("isAlwaysEdible", true);
        data.put("material", "rock");
        data.put("hardness", 2.0);
        data.put("resistance", 10.0);
        data.put("soundOnStep", "GROUND");
        data.put("unbreakable", false);
        data.put("harvestTool", "pickaxe");
        data.put("harvestLevel", 0);
        data.put("lightOpacity", 0);
        data.put("texture", new Texture());
        List<Object> creativeTabs = new ArrayList<>();
        creativeTabs.add(new TabValue("MISC"));
        creativeTabs.add(new TabValue("CUSTOM:ruby_tab"));
        data.put("creativeTabs", creativeTabs);
        root.put("data", data);
        root.put("generator", new Generator());

        List<ItemWrapper> items = new ArrayList<>();
        items.add(new ItemWrapper());
        List<TabWrapper> tabs = new ArrayList<>();
        tabs.add(new TabWrapper());
        List<BlockWrapper> blocks = new ArrayList<>();
        blocks.add(new BlockWrapper());
        Map<String, Object> types = new HashMap<>();
        types.put("items", items);
        types.put("tabs", tabs);
        types.put("blocks", blocks);
        root.put("types", types);

        Files.createDirectories(output);
        render(configuration, root, "modbase/mod.java.ftl", output.resolve("TestMod.java"));
        render(configuration, root, "modbase/mcmod.info.ftl", output.resolve("mcmod.info"));
        render(configuration, root, "elementinits/items.java.ftl", output.resolve("TestModItems.java"));
        render(configuration, root, "elementinits/tabs.java.ftl", output.resolve("TestModTabs.java"));
        render(configuration, root, "elementinits/blocks.java.ftl", output.resolve("TestModBlocks.java"));
        render(configuration, root, "item/item.java.ftl", output.resolve("RubyItem.java"));
        render(configuration, root, "block/block.java.ftl", output.resolve("RubyBlock.java"));

        System.out.println("RENDER SMOKE PASSED: " + output.toAbsolutePath());
    }

    private static void render(Configuration configuration, Map<String, Object> root,
            String templateName, Path output) throws Exception {
        Template template = configuration.getTemplate(templateName);
        StringWriter writer = new StringWriter();
        template.process(root, writer);
        Files.writeString(output, writer.toString(), StandardCharsets.UTF_8);
    }

    public static final class Settings {
        public String getModID() {
            return "testmod";
        }

        public String getModName() {
            return "Test Mod";
        }

        public String getDescription() {
            return "A test mod.";
        }

        public String getVersion() {
            return "1.0";
        }

        public String getAuthor() {
            return "LitQA";
        }

        public String getCredits() {
            return "Test credits.";
        }

        public String getWebsiteURL() {
            return "";
        }

        public String getUpdateURL() {
            return "";
        }
    }

    public static final class JavaConventions {
        public String escapeStringForJava(String value) {
            return value.replace("\\", "\\\\").replace("\"", "\\\"");
        }
    }

    public static final class Texture {
        public boolean isEmpty() {
            return false;
        }

        public String namespace() {
            return "testmod";
        }

        public String name() {
            return "ruby";
        }
    }

    public static final class ItemWrapper {
        public ModElement getModElement() {
            return new ModElement();
        }
    }

    public static final class BlockWrapper {
        public ModElement getModElement() {
            return new ModElement("ruby_block", "Ruby");
        }
    }

    public static final class TabWrapper {
        public ModElement getModElement() {
            return new ModElement("ruby_tab", "Ruby Tab");
        }

        public boolean isShowSearch() {
            return true;
        }

        public ItemValue getIcon() {
            return new ItemValue("Items.APPLE", "Items.apple");
        }
    }

    public static final class TabValue {
        private final String value;

        public TabValue(String value) {
            this.value = value;
        }

        public String getUnmappedValue() {
            return value;
        }

        public String getMappedValue(int index) {
            return index == 0 ? value : "";
        }
    }

    public static final class ItemValue {
        private final String unmapped;
        private final String mapped;

        public ItemValue(String unmapped, String mapped) {
            this.unmapped = unmapped;
            this.mapped = mapped;
        }

        public String getUnmappedValue() {
            return unmapped;
        }

        public String getMappedValue(int index) {
            return index == 0 ? mapped : "";
        }
    }

    public static final class Generator {
        public String map(String value, String mapping) {
            if ("materials".equals(mapping)) {
                return value;
            }
            if ("stepsounds".equals(mapping)) {
                return "GROUND".equals(value) ? "soundTypeGravel" : "soundTypeStone";
            }
            return "CreativeTabs.tabMisc";
        }

        public String getRegistryNameFromFullName(String value) {
            return value.replace("CUSTOM:", "");
        }
    }

    public static final class ModElement {
        private final String registryName;
        private final String name;

        public ModElement() {
            this("ruby", "Ruby");
        }

        public ModElement(String registryName, String name) {
            this.registryName = registryName;
            this.name = name;
        }

        public String getRegistryName() {
            return registryName;
        }

        public String getRegistryNameUpper() {
            return registryName.toUpperCase(java.util.Locale.ROOT);
        }

        public String getName() {
            return name;
        }
    }
}
