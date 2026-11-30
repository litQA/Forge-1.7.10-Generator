<#-- @formatter:off -->
<#--
  Forge 1.7.10 plain item.

  Only fields that are implemented by the A batch are read here. Unsupported
  fields are hidden by item.definition.yaml so that generated code never
  silently drops a configured behavior.
-->
package ${package}.item;

import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;

public class ${name}Item extends Item {

    public ${name}Item() {
        setUnlocalizedName("${modid}.${registryname}");
        <#if data.texture?has_content>
        setTextureName("${data.texture.namespace()}:${data.texture.name()}");
        <#else>
        setTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(CreativeTabs.tabMisc);

        <#if (data.damageCount!0) != 0>
        setMaxStackSize(1);
        setMaxDamage(${data.damageCount});
        <#elseif (data.stackSize!64) != 64>
        setMaxStackSize(${data.stackSize});
        </#if>
    }

    <#assign rarity = (data.rarity!"COMMON")?lower_case>
    <#if rarity != "common">
    @Override
    public EnumRarity getRarity(ItemStack stack) {
        return EnumRarity.${rarity};
    }
    </#if>

    @Override
    public int getItemEnchantability() {
        return ${data.enchantability!0};
    }
}
<#-- @formatter:on -->
