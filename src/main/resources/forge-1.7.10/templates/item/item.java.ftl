<#-- @formatter:off -->
<#--
  Forge 1.7.10 item.

  Only fields implemented by the A batch are read here. Unsupported fields are
  hidden by item.definition.yaml so that generated code never silently drops a
  configured behavior.
-->
<#include "/creativeTabs.ftl">
package ${package}.item;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemFood;
import net.minecraft.item.ItemStack;

public class ${name}Item extends <#if (data.isFood)!false>ItemFood<#else>Item</#if> {

    public ${name}Item() {
        <#if (data.isFood)!false>
        super(${(data.nutritionalValue)!0}, ${(data.saturation)!0}f, ${((data.isMeat)!false)?c});
        </#if>
        setUnlocalizedName("${modid}.${registryname}");
        <#if data.texture?has_content>
        setTextureName("${data.texture.namespace()}:${data.texture.name()}");
        <#else>
        setTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
        <#if (data.isFood)!false && (data.isAlwaysEdible)!false>
        setAlwaysEdible();
        </#if>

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

    <#if (((data.creativeTabs)![])?size gt 1)>
    @Override
    @SideOnly(Side.CLIENT)
    public void getSubItems(Item item, CreativeTabs tab, List subItems) {
        <#list ((data.creativeTabs)![]) as creativeTab>
        if (tab == ${creativeTabValue([creativeTab])}) {
            subItems.add(new ItemStack(item));
        }
        </#list>
    }
    </#if>
}
<#-- @formatter:on -->