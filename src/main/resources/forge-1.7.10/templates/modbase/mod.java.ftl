<#-- @formatter:off -->
<#--
  Forge 1.7.10 base mod class.

  This file is regenerated on each build. Only the small A-batch surface is
  wired here; additional initialization hooks are added with their elements.
-->
package ${package};

import cpw.mods.fml.common.Mod;
import cpw.mods.fml.common.event.FMLPreInitializationEvent;

@Mod(modid = "${modid}", name = "${JavaConventions.escapeStringForJava(settings.getModName())}", version = "${JavaConventions.escapeStringForJava(settings.getVersion())}")
public class ${JavaModName} {

    public static final String MODID = "${modid}";
    public static final String NAME = "${JavaConventions.escapeStringForJava(settings.getModName())}";
    public static final String VERSION = "${JavaConventions.escapeStringForJava(settings.getVersion())}";

    @Mod.EventHandler
    public void preInit(FMLPreInitializationEvent event) {
        <#if (types.tabs![])?has_content>
        ${package}.init.${JavaModName}Tabs.load();
        </#if>
        <#if (types.items![])?has_content>
        ${package}.init.${JavaModName}Items.init();
        </#if>
        <#if (types.blocks![])?has_content>
        ${package}.init.${JavaModName}Blocks.init();
        </#if>
    }
}
<#-- @formatter:on -->
