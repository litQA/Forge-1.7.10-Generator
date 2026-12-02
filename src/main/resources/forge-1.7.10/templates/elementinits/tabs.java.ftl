<#-- @formatter:off -->
<#include "/mcitems.ftl">
<#--
  Forge 1.7.10 creative tabs.

  CreativeTabs#getTabIconItem returns an Item in 1.7.10, so the configured
  MCItem is converted to an ItemStack and then to its item. The stack itself
  is still returned by CreativeTabs#getIconItemStack.
-->
package ${package}.init;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;

public class ${JavaModName}Tabs {

    <#list types.tabs as tab>
    public static CreativeTabs TAB_${tab.getModElement().getRegistryNameUpper()};
    </#list>

    public static void load() {
        <#list types.tabs as tab>
        TAB_${tab.getModElement().getRegistryNameUpper()} = new CreativeTabs("${modid}.${tab.getModElement().getRegistryName()}") {
            private final Item tabIcon = (${mappedMCItemToItemStackCode(tab.icon)}).getItem();

            <#if tab.showSearch>
            @Override
            @SideOnly(Side.CLIENT)
            public boolean hasSearchBar() {
                return true;
            }

            @Override
            @SideOnly(Side.CLIENT)
            public String getBackgroundImageName() {
                return "item_search.png";
            }
            </#if>

            @Override
            @SideOnly(Side.CLIENT)
            public Item getTabIconItem() {
                return tabIcon;
            }
        };
        </#list>
    }
}
<#-- @formatter:on -->
