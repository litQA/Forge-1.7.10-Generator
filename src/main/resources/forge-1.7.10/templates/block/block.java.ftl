<#-- @formatter:off -->
<#--
  Forge 1.7.10 plain block.

  The first block batch is a full cube with no tile entity and no per-tick
  callbacks. Keeping it stateless avoids the common 1.7.10 performance trap of
  doing work in onBlockActivated/onRandomTick for every block instance.
-->
<#include "/creativeTabs.ftl">
package ${package}.block;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
import net.minecraft.block.material.Material;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;

public class ${name}Block extends Block {

    public ${name}Block() {
        super(Material.${generator.map((data.material!"rock"), "materials")});
        setBlockName("${modid}.${registryname}");
        <#if data.texture?has_content>
        setBlockTextureName("${data.texture.namespace()}:${data.texture.name()}");
        <#else>
        setBlockTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
        setHardness(${(data.hardness!1.0)?c}f);
        setResistance(${(data.resistance!10.0)?c}f);
        setStepSound(Block.${generator.map((data.soundOnStep!"stone"), "stepsounds")});
        <#if (data.unbreakable)!false>
        setBlockUnbreakable();
        </#if>
        <#if (data.harvestTool!"")?has_content>
        setHarvestLevel("${data.harvestTool}", ${(data.harvestLevel!0)});
        </#if>
        <#if (data.lightOpacity!0) != 0>
        setLightOpacity(${data.lightOpacity});
        </#if>
    }

    <#if (((data.creativeTabs)![])?size gt 1)>
    @Override
    @SideOnly(Side.CLIENT)
    public void getSubBlocks(Item itemIn, CreativeTabs tab, List list) {
        <#list ((data.creativeTabs)![]) as creativeTab>
        if (tab == ${creativeTabValue([creativeTab])}) {
            list.add(new ItemStack(itemIn));
        }
        </#list>
    }
    </#if>
}
<#-- @formatter:on -->
