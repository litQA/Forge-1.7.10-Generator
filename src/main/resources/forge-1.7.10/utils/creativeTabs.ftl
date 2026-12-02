<#--
  Resolves the creative tab used by an element.

  Forge 1.7.10 stores one default tab on Item/Block. Elements with multiple
  selected tabs additionally override getSubItems to expose the stack in each
  selected tab.
-->
<#function creativeTabValue tabs defaultTab="CreativeTabs.tabMisc">
    <#if !tabs?has_content>
        <#return defaultTab>
    </#if>

    <#assign tab = tabs?first>
    <#assign raw = tab.getUnmappedValue()>

    <#if !raw?has_content || raw == "No creative tab entry">
        <#return defaultTab>
    <#elseif raw?starts_with("CUSTOM:")>
        <#return package + ".init." + JavaModName + "Tabs.TAB_" + generator.getRegistryNameFromFullName(raw)?upper_case>
    <#else>
        <#return generator.map(raw, "tabs")>
    </#if>
</#function>
