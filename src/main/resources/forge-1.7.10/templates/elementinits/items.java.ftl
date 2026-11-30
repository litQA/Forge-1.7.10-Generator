<#-- @formatter:off -->
<#--
  Forge 1.7.10 item registration.

  MCreator note: this file is regenerated on each build.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.item.Item;

public class ${JavaModName}Items {

<#list types.items as item>
    public static final Item ${item.getModElement().getRegistryNameUpper()} = new ${package}.item.${item.getModElement().getName()}Item();
</#list>

    public static void init() {
<#list types.items as item>
        GameRegistry.registerItem(${item.getModElement().getRegistryNameUpper()}, "${item.getModElement().getRegistryName()}");
</#list>
    }
}
<#-- @formatter:on -->
