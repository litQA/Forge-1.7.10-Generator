<#--
  Forge 1.7.10 MCItem helpers.

  Mapped values use the two-column form of mappings/blocksitems.yaml:
    index 0 -> Java expression (example: Blocks.STONE#1)
    index 1 -> registry name (example: stone#1)
-->
<#function mcItemRaw mappedItem>
    <#if !mappedItem??>
        <#return "">
    <#elseif mappedItem?is_hash>
        <#assign raw = (mappedItem.getUnmappedValue())!"" >
        <#if raw?has_content>
            <#return raw>
        </#if>
        <#assign mapped = (mappedItem.getMappedValue(0))!"" >
        <#if mapped?has_content>
            <#return mapped>
        </#if>
        <#return mappedItem?string>
    <#else>
        <#return mappedItem?string>
    </#if>
</#function>

<#function mcItemMapped mappedItem index=0>
    <#if !mappedItem??>
        <#return "Items.apple">
    <#elseif mappedItem?is_hash>
        <#assign value = (mappedItem.getMappedValue(index))!"" >
        <#if value?has_content>
            <#return value>
        </#if>
        <#return (mappedItem.getUnmappedValue())!"Items.apple">
    <#else>
        <#return mappedItem?string>
    </#if>
</#function>

<#function mcItemIsCustom mappedItem>
    <#return mcItemRaw(mappedItem)?starts_with("CUSTOM:")>
</#function>

<#function mappedMCItemToItemStackCode mappedItem amount=1>
    <#if !mappedItem??>
        <#return "new ItemStack(Items.apple, " + amount + ")">
    <#elseif mcItemIsCustom(mappedItem)>
        <#assign elementName = mcItemRaw(mappedItem)?replace("CUSTOM:", "")>
        <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
        <#if element?has_content && (element.getTypeString() == "block" || element.getTypeString() == "plant")>
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Blocks." + element.getRegistryNameUpper() + ", " + amount + ")">
        <#elseif element?has_content>
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Items." + element.getRegistryNameUpper() + ", " + amount + ")">
        <#else>
            <#return "new ItemStack(Items.apple, " + amount + ")">
        </#if>
    <#else>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#assign parts = mapped?split("#")>
            <#return "new ItemStack(" + parts[0] + ", " + amount + ", " + parts[1] + ")">
        <#else>
            <#return "new ItemStack(" + mapped + ", " + amount + ")">
        </#if>
    </#if>
</#function>
