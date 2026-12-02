<#-- @formatter:off -->
<#--
  Forge 1.7.10 block registration.

  Registration is done once in preInit. No item form is generated separately:
  GameRegistry.registerBlock creates the ItemBlock and registers its renderer.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.block.Block;

public class ${JavaModName}Blocks {

<#list types.blocks as block>
    public static final Block ${block.getModElement().getRegistryNameUpper()} = new ${package}.block.${block.getModElement().getName()}Block();
</#list>

    public static void init() {
<#list types.blocks as block>
        GameRegistry.registerBlock(${block.getModElement().getRegistryNameUpper()}, "${block.getModElement().getRegistryName()}");
</#list>
    }
}
<#-- @formatter:on -->
