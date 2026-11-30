<#-- @formatter:off -->
[{
    "modid": "${settings.getModID()?json_string}",
    "name": "${settings.getModName()?json_string}",
    "description": "${(settings.getDescription()!"")?json_string}",
    "version": "${settings.getVersion()?json_string}",
    "mcversion": "1.7.10",
    "url": "${(settings.getWebsiteURL()!"")?json_string}",
    "updateUrl": "${(settings.getUpdateURL()!"")?json_string}",
    "authorList": [<#if settings.getAuthor()?has_content>"${settings.getAuthor()?json_string}"</#if>],
    "credits": "${(settings.getCredits()!"")?json_string}",
    "logoFile": "",
    "screenshots": [],
    "dependencies": ["forge@[10.13.4.1614,)"]
}]
<#-- @formatter:on -->
