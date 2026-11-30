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
        data.put("texture", new Texture());
        root.put("data", data);

        List<ItemWrapper> items = new ArrayList<>();
        items.add(new ItemWrapper());
        Map<String, Object> types = new HashMap<>();
        types.put("items", items);
        root.put("types", types);

        Files.createDirectories(output);
        render(configuration, root, "modbase/mod.java.ftl", output.resolve("TestMod.java"));
        render(configuration, root, "modbase/mcmod.info.ftl", output.resolve("mcmod.info"));
        render(configuration, root, "elementinits/items.java.ftl", output.resolve("TestModItems.java"));
        render(configuration, root, "item/item.java.ftl", output.resolve("RubyItem.java"));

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

    public static final class ModElement {
        public String getRegistryName() {
            return "ruby";
        }

        public String getRegistryNameUpper() {
            return "RUBY";
        }

        public String getName() {
            return "Ruby";
        }
    }
}
