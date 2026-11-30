# Minecraft Forge 1.7.10 Generator for MCreator 2026.3 — 可行性评估

> 评估对象：在 MCreator 2026.3 中开发一个面向 Minecraft 1.7.10 / Forge 10.13.4.1614 的模组生成器。
> 评估基线：`user_docs/standards-generator.md`、`user_docs/data_table.md`、官方 `generator-26.3.x`。
> 本文只做评估，不包含生成器实现。

## 0. 结论摘要

**结论：有条件可行；但“完整复刻官方 26.3 功能”不可行，必须把目标收缩为 A/B 级子集。**

三个最重要的判断：

1. **P0 构建链冲突**：MCreator 2026.3 自带 JDK 25，而 data_table 指定的 Gradle 4.4.1 无法在 Java 25 上启动。实测：
   - 直接运行：`Failed to load native library 'native-platform.dll' for Windows 11 amd64.`
   - 关闭 native 后：`Could not determine java version from '25.0.5.1'.`
   这不是生成器模板能解决的问题，必须先决定“外部 JDK 8”还是“升级构建栈”。
2. **1.7.10 的 Mixin 可行，但不是万能替代**。推荐 **UniMixins 0.8.5**（Unlicense、MixinExtras、兼容 SpongeMixins/GTNH 生态）；GTNHMixins 0.8.5 作为 GTNH 向备选；SpongeMixins 0.7.11 只作为旧整合包兼容模式。Mixin 适合补少量行为/渲染/访问权限，不适合替代 1.7.10 缺失的数据驱动系统。
3. **功能分级结果**：37 个官方元素定义中，主模板 **A 8 / B 22 / C 4 / D 3**；按“完整官方功能”口径则是 **A 2 / B 9 / C 19 / D 7**。差距主要来自 1.7.10 没有数据包、JSON 配方/战利品表/进度、1.9+ 战斗与双持、1.13+ 函数、1.20+ 盔甲纹饰等。

**建议**：先做一次“构建链 + 一个最小 Mixin”技术验证（2–3 周），通过后再进入生成器开发；否则会在错误的地基上重写大量模板。

---

## 1. 评估口径

### 1.1 “官方 26.3 完整功能”是什么规模

对 `generator-26.3.x` 的静态统计：

| 项目 | 数量 |
|---|---:|
| 元素定义 `.definition.yaml` | 37 |
| `templates/` 下的模板文件 | 164 |
| 全生成器 `.ftl`（含 procedure/trigger） | 854 |
| procedure 模板 | 513 |
| trigger 模板 | 65 |
| 使用 `type: mixin` 的元素定义 | 1（biome） |

官方 26.3 的功能不是“37 个 Java 模板”，而是：37 类元素 + 513 个过程块 + 65 个触发器 + 大量 JSON 数据文件 + 资源/模型/语言文件 + datapack 导入。1.7.10 生成器要逐一替换这些生成物。

### 1.2 分级定义

| 级别 | 定义 | 典型特征 |
|---|---|---|
| **A 轻松实现** | 1.7.10 有直接对应 API，改模板/注册即可 | 不需要 Mixin；不需要模拟缺失系统 |
| **B 复杂实现** | API 存在但架构不同，或需要少量 Mixin/ASM | 需要重写生命周期、网络、渲染、注册逻辑 |
| **C 极难实现** | 1.7.10 没有直接对应，需要复杂模拟或多处注入 | 需要自定义系统、事件链、NBT/包模拟，维护成本高 |
| **D 不可能/高危险** | 依赖 1.8+ 才引入的系统，或实现会破坏兼容性/稳定性 | 不建议做；做了也应默认关闭 |

> 表中的“主模板级”指该元素的**基础生成能力**；“完整功能级”指把官方 26.3 该元素的**全部选项**都移植过来。两者不同，是因为很多元素“基础能用，完整很难”。

---

## 2. 评估 1：1.7.10 的 Mixin 方案

### 2.1 1.7.10 的加载机制与官方 26.3 的根本差异

官方 26.3 用 NeoForge 的原生机制：

- `mixin.fragment.yaml` 生成 `@RESROOT/@modid.mixins.json`；
- `neoforge.mods.toml.ftl` 在 `fragments.mixin?size != 0` 时输出 `[[mixins]] config = "..."`；
- 元素定义通过 `fragments: [{type: mixin, content: [...]}]` 声明要注入的类。

1.7.10 没有这套东西。它有的是 FML 的 **cascading tweaker**：

- `cpw.mods.fml.relauncher.CoreModManager` 读取 manifest 的 `TweakClass`、`TweakOrder`、`FMLCorePlugin`、`FMLCorePluginContainsFMLMod`；
- `handleCascadingTweak(...)` 会把 mod jar 加入 classloader 并调用 `injectCascadingTweak(...)`；
- 因此可以在 mod jar 的 manifest 中挂 `org.spongepowered.asm.launch.MixinTweaker`，再由 `MixinConfigs` 指定配置。

**结论**：1.7.10 不需要改 FML，也不需要把 Mixin 塞进 MCreator 核心；用 manifest + TweakClass 即可完成引导。真正难的是 **生产环境 refmap/reobf**，不是“怎么启动”。

### 2.2 候选加载器对比

| 加载器 | Mixin 版本 | ASM | MixinExtras | 早期/晚期 | 许可证 | 适配判断 |
|---|---|---|---:|---|---|---|
| SpongeMixins | 0.7.11 / 0.7.12 | 5.2 | 无 | 手动 classpath | MIT | 旧整合包兼容性最好；功能少，AP 有已知 bug |
| MixinBooterLegacy | 0.8.2 | 5.2 | 无 | 有 | 见项目 | 可用，但生态逐渐被 GTNH/UniMixins 取代 |
| GasStation | 0.8.5-GasMix | 5.2 | 有 | 有 | 见项目 | 功能多，但历史兼容性争议较大 |
| GTNHMixins | 0.8.5-GTNH | 9.4 | 有 | 有（`IEarlyMixinLoader` / `ILateMixinLoader`） | LGPL-3 | GTNH 整合包首选；需要遵守 LGPL |
| **UniMixins** | **0.8.5-UniMix** | **9.4** | **有** | **有（兼容 SpongeMixins/GTNH 扩展）** | **Unlicense（部分模块例外）** | **新项目综合最优** |

关键事实：

- **0.7.11 与 0.8.5 不兼容**：配置里的 `minVersion`、注入注解、ASM 版本都不同；不能用一个配置同时覆盖两者。
- **MixinExtras 很重要**：`@WrapOperation`、`@ModifyExpressionValue`、`@ModifyReturnValue`、`@Local` 等能让多个生成功能注入同一个 vanilla 方法时更不容易互相冲突。0.7.11 只有 `@Inject`/`@Redirect`/`@ModifyArg` 等，生成器很容易产出互相覆盖的注入。
- **不要 shade Mixin 进每个生成的 mod**：多个 mod 各自带一份 Mixin/ASM 会产生类冲突；应依赖一个独立的 loader mod。
- **跨 mod 注入是另一个难度等级**：1.7.10 的 Mixin 默认发生在 Forge 发现普通 mod 之前；要注入其他 mod，需要 SpongeMixins 的 classpath hack 或 GTNHMixins 的 `ILateMixinLoader`/`@LateMixin`。这属于 C 级，不建议放进 v1。

### 2.3 推荐方案

**主方案：UniMixins 0.8.5 + 独立 loader 依赖 + 条件式 Mixin 生成。**

理由：

1. **许可证最友好**：Unlicense，适合 CC BY-NC 4.0 的生成器项目；GTNHMixins 是 LGPL-3，若打包/分发需要额外合规。
2. **功能足够**：0.8.5、MixinExtras、ASM 9.4、早期/晚期加载、对 SpongeMixins/GTNH 的兼容层。
3. **对工作区友好**：仍然使用 `org.spongepowered.asm.launch.MixinTweaker` 作为 `TweakClass`，生成器的 manifest/build.gradle 逻辑与 SpongeMixins 配方兼容。
4. **可降级**：如果目标整合包只装了 SpongeMixins 0.7.11，生成器可以切换到“legacy 模式”，只生成 0.7.11 支持的注入，并设置 `minVersion: "0.7.11"`。

**备选：GTNHMixins 0.8.5**，如果明确面向 GTNH/GTNH 衍生整合包；它的早期/晚期加载更成熟，但 LGPL 合规和包体更大。注意：UniMixins 自己的 README 对“需要晚期注入的新 mod”推荐 GTNHMixins；因此 **v1 只做自身 mod 的早期注入时选 UniMixins，若 v1 就要跨 mod 晚期注入则选 GTNHMixins**。

**不推荐：直接把 Mixin 0.8.5 shade 进生成 mod**。这会把 loader 冲突、ASM 冲突、Java 8 兼容问题全部转嫁给每个用户。

> **配方与 loader 的关系**：2.5 中的 SpongeMixins 配方以公开文档为“可验证基线”，因为它的 TweakClass/manifest/refmap 流程最完整。UniMixins 与 SpongeMixins 的 `TweakClass` 都是 `org.spongepowered.asm.launch.MixinTweaker`，manifest/refmap/reobf 写法可以复用；GTNHMixins 的基础 Mixin 也走同一入口，但它的 early/late 加载需要 `IEarlyMixinLoader`/`ILateMixinLoader` 和 `FMLCorePlugin`，不能只换 jar。实现时必须锁定精确 loader 版本并做启动检测，不能依赖“用户自己装一个随便的版本”。
>
> **MixinExtras 的兼容策略**：`@WrapOperation` 等注解由 loader 内置的 MixinExtras 提供，不能假设所有 0.7.11 环境都有。生成器应把“需要 MixinExtras”的功能标记为需要 0.8.5 loader；在 legacy 模式下改用 `@Inject`/`@Redirect` 或直接不生成。

### 2.4 工作区集成设计（生成器侧）

官方 26.3 的 `mixin.fragment.yaml` 只有 4 行，这个模式可以直接借用：

```yaml
# mixin.fragment.yaml
templates:
  - template: modbase/mixin.json.ftl
    writer: json
    name: "@RESROOT/@modid.mixins.json"
```

`modbase/mixin.json.ftl` 生成 1.7.10 版本：

```json
{
  "required": true,
  "minVersion": "0.8.3",
  "package": "${package}.mixin",
  "refmap": "mixins.${modid}.refmap.json",
  "target": "@env(DEFAULT)",
  "compatibilityLevel": "JAVA_8",
  "mixins": [ <#list fragments.mixin as mixin>"${mixin}"<#sep>,</#list> ],
  "client": [],
  "injectors": { "defaultRequire": 1 }
}
```

元素定义按官方 biome 的方式声明：

```yaml
global_templates:
  - template: biome/mixin_example.java.ftl
    condition: "${biomes?filter(e -> e.needsMixin())?size != 0}"
    name: "@SRCROOT/@BASEPACKAGEPATH/mixin/ExampleMixin.java"

fragments:
  - type: mixin
    condition: "${biomes?filter(e -> e.needsMixin())?size != 0}"
    content: [ ExampleMixin ]
```

这样做的优点：

- **只在该功能被选中时生成**，普通 1.7.10 mod 不会被迫依赖 Mixin loader；
- `fragments.mixin` 与官方模板语义一致，后续移植官方定义时改动小；
- Mixin 类、配置、manifest 三者由同一条件驱动，不会出现“配置里有类但没生成”的半成品。

### 2.5 构建链配方（FG1.2 路线）

如果选 UniMixins，其 ForgeGradle 1.2 示例（JitPack，版本必须按 release 锁定）核心是：

```groovy
repositories { maven { url 'https://jitpack.io' } }

dependencies {
    // Gradle 4.4.1 / FG1.2 环境用 compile；不要照搬现代 Gradle 的 implementation
    compile "com.github.LegacyModdingMC.UniMixins:unimixins-all-1.7.10:<version>:dev"
}

runClient {
    args("--tweakClass", "org.spongepowered.asm.launch.MixinTweaker")
}
runServer {
    args("--tweakClass", "org.spongepowered.asm.launch.MixinTweaker")
}
```

UniMixins 的示例使用 `com.github.GTNewHorizons:ForgeGradle:1.2.11` 分支；如果 data_table 要求严格的官方 `ForgeGradle:1.2-SNAPSHOT`，需要单独验证该组合。普通 `@Mixin` 不需要 `FMLCorePlugin`；只有使用 `IEarlyMixinLoader` 时才需要。只要 mod 里有 `@Mod` 类，`FMLCorePluginContainsFMLMod: true` 与 `ForceLoadAsMod: true` 仍必须同时设置。

SpongeMixins 的公开配方则验证了更“原生”的 1.7.10 + FG1.2 路线，核心是：

```groovy
def refMap = "${tasks.compileJava.temporaryDir}/mixins.${modid}.refmap.json"
def mixinSrg = "${tasks.reobf.temporaryDir}/mixins.srg"

jar {
    from refMap
    manifest {
        attributes(
            'TweakClass': 'org.spongepowered.asm.launch.MixinTweaker',
            'MixinConfigs': "mixins.${modid}.json",
            'FMLCorePluginContainsFMLMod': 'true',
            'ForceLoadAsMod': 'true'
        )
    }
}
reobf { addExtraSrgFile mixinSrg }
```

编译期还需要 0.8 的 annotation processor（0.7.11 的 AP 有父类定位 bug）：

```groovy
options.compilerArgs += [
    '-processorpath', projectDir.absolutePath + '/mixin-0.8-SNAPSHOT.jar',
    '-processor',
    'org.spongepowered.tools.obfuscation.MixinObfuscationProcessorInjection,' +
    'org.spongepowered.tools.obfuscation.MixinObfuscationProcessorTargets',
    '-AreobfSrgFile=' + tasks.reobf.srg,
    '-AoutSrgFile=' + mixinSrg,
    '-AoutRefMapFile=' + refMap
]
```

开发环境还要在 `runClient`/`runServer` 参数中加：

```text
--tweakClass org.spongepowered.asm.launch.MixinTweaker
--mixin mixins.<modid>.json
```

**已知坑（必须写进实现任务）**：

- `build/tmp/reobf/mixins.srg (Can't find given file)`：先运行一次 Minecraft 才会生成；干净 CI 构建会踩到。
- 解决方案 A：在构建前显式执行生成 srg 的任务；
- 解决方案 B：把 1.7.10 的 `mcp-srg.srg` 预生成并随生成器/工作区模板提供，`-AreobfSrgFile` 指向它，绕开“先跑游戏才能编译”的鸡生蛋问题。
- `refmap` 必须被打进最终 jar；只在 dev 环境验证通过不算成功。
- `FMLCorePluginContainsFMLMod` 和 `ForceLoadAsMod` 必须同时设置，否则 Forge 可能不把该 jar 当 mod 加载。
- `TweakOrder` 不是必须；除非有多个 tweaker 的明确顺序需求，不要乱设。

### 2.6 Mixin 适用/不适用清单

| 适合用 Mixin | 不适合用 Mixin |
|---|---|
| 给 vanilla 类加一个字段/方法 | 重建整套 GUI/容器/网络协议 |
| 修改一个方法的返回值/参数 | 替代数据包、JSON 配方、战利品表、进度 |
| 访问 private 字段/方法 | 实现完整维度/世界生成/群系源 |
| 给 vanilla 类加接口 | 让 1.7.10 获得 1.9+ 战斗/双持/盾牌 |
| 注入渲染层、HUD、tick | 大规模跨 mod 兼容层 |
| 修复 vanilla bug 或补一个 hook | 运行用户上传的任意 Mixin 代码 |

**重要判断**：1.7.10 生成器的主要工作量不是“注入”，而是“用 1.7.10 的 API 重新实现 26.3 的生成物”。Mixin 只能解决少量缺口；把 C/D 级功能都寄希望于 Mixin，会导致生成器变成不可维护的 ASM 补丁集合。

### 2.7 Mixin 方案分级

| 方案 | 级别 | 说明 |
|---|---|---|
| 单个 vanilla/Forge 目标的基础 `@Inject`/`@Redirect` | **B** | 配方成熟，但 refmap/reobf 必须验证 |
| 多个功能用 MixinExtras 注入同一目标 | **B/C** | 冲突管理、优先级、局部变量捕获复杂 |
| 跨 mod 晚期注入 | **C** | 加载顺序、类可用性、可选依赖都脆弱 |
| 运行时生成/加载任意 Mixin | **D** | 安全、类验证、崩溃风险；不应提供 |
| 每个 mod shade 一份 Mixin | **D** | 必然的类/ASM 冲突 |

---

## 3. 评估 2：官方 26.3 功能分级

### 3.1 总表（37 个元素定义）

| # | 元素 | 官方 26.3 代表能力 | 1.7.10 对应/缺口 | 主模板 | 完整功能 | 理由 |
|---:|---|---|---|---:|---:|---|
| 1 | achievement | advancement JSON、criteria、rewards | `Achievement`/`StatBase`，无 criteria JSON | B | C | 图标/父成就/显示可做；criteria/rewards 要事件模拟 |
| 2 | armor | `ItemArmor`、装备 JSON、自定义模型 | `ItemArmor` + `ModelBiped` | A | C | 基础盔甲直接映射；自定义模型/装备数据要重写 |
| 3 | armortrim | 锻造纹饰、纹饰材料 JSON | 无（1.20+） | D | D | 无对应系统；NBT/模型模拟高危险 |
| 4 | attribute | 全局属性注册、范围/默认值 | `IAttribute`/`RangedAttribute`，无注册表 | B | B | 可注册，但同步/持久化要自己补 |
| 5 | bannerpattern | 旗帜图案 JSON/tag | 无（旗帜 1.8+） | D | D | 无对应物品/渲染系统 |
| 6 | biome | JSON 群系、多噪声源、树木/结构 | `BiomeGenBase`/`BiomeManager` | B | C | 基础群系可做；洞穴/下界分布、群系源要模拟 |
| 7 | block | blockstate、方块实体、库存、渲染类型、战利品 | `Block`/`TileEntity`/`IInventory` | A | C | 基础方块容易；1.21 数据组件/能力/渲染管线缺失 |
| 8 | code | 自定义 Java 代码 | 直接写 Java | A | A | 无 API 代沟 |
| 9 | command | Brigadier 命令树 | `ICommand`/`CommandBase` | B | B | 可做；补全/权限/子命令要手写 |
| 10 | damagetype | 伤害类型 JSON/tag/缩放 | `DamageSource` 类 | B | C | 自定义伤害源可做；tag/缩放/死亡消息要模拟 |
| 11 | dimension | 维度 JSON、传送门、天空盒 | `WorldProvider`/`DimensionManager`/`Teleporter` | B | C | 基础维度/传送门可做；自定义天空盒/区块生成难 |
| 12 | enchantment | 附魔 JSON/tag | `Enchantment` | B | B | 可注册；数值/兼容/战利品规则要手写 |
| 13 | feature | configured/placed feature、结构 feature | `IWorldGenerator`/`WorldGenMinable` | B | C | 简单矿脉/植被可做；NBT 结构/拼图难 |
| 14 | fluid | Fluid/FluidType/桶 | `Fluid`/`BlockFluidClassic`/`IFluidHandler` | B | C | 基础流体可做；渲染/物理/类型系统要重写 |
| 15 | function | 数据包函数 | 无（1.7.10 无函数/数据包） | D | D | 无对应执行模型 |
| 16 | gamerule | 全局游戏规则注册 | `GameRules`，无注册表 | B | C | 可加规则；同步/UI/持久化要补 |
| 17 | gui | Menu/Screen/Container/Slot/网络消息 | `GuiScreen`/`Container`/`IGuiHandler` | B | C | 简单 GUI 可做；复杂组件/数据同步要重写 |
| 18 | item | 物品模型、食物、库存、音乐唱片、旗帜图案 | `Item`/`ItemFood`/`IInventory` | A | C | 基础物品容易；能力/数据组件/1.21 特性缺失 |
| 19 | itemextension | 燃料、堆肥 | `IFuelHandler`；无堆肥 | B | C | 燃料可做；堆肥系统要模拟 |
| 20 | keybind | KeyMapping + 网络消息 | `KeyBinding` | B | B | 可做；按键冲突/同步要手写 |
| 21 | livingentity | 生物、渲染、AI、刷怪蛋、弹射物 | `EntityLivingBase`/`EntityMob`/`ModelBase` | B | C | 基础生物可做；1.21 属性/袭击者/振动系统缺失 |
| 22 | loottable | 战利品表 JSON、池、条件 | 硬编码掉落 | C | D | 可用代码模拟简单掉落；完整表系统不可行 |
| 23 | overlay | HUD 覆盖层 | `RenderGameOverlayEvent` | B | B | 可做；复杂布局/动画要手写 |
| 24 | painting | 画变体 JSON/tag | `EntityPainting.EnumArt` 固定枚举 | C | D | 自定义画需要反射/ASM，风险高 |
| 25 | particle | 粒子类型 JSON/注册 | `EntityFX`/`EffectRenderer` | B | C | 自定义粒子可做；类型/渲染管线要重写 |
| 26 | plant | 作物/树苗/世界生成/掉落 | `BlockBush`/`BlockCrops`/`BlockSapling` | A | B | 基础植物直接映射；双高/自定义生长要补 |
| 27 | potion | 药水/酿造/喷溅/滞留 | `Potion`/`PotionEffect`/酿造 | B | C | 基础药水可做；喷溅/滞留是 1.8/1.9+ |
| 28 | potioneffect | 自定义状态效果 | `PotionEffect` | B | B | 可做；粒子/图标/叠加规则要手写 |
| 29 | procedure | 可视化过程 → Java | 纯 Java | A | C | 核心系统可移植；513 个块里大量 1.9+ API |
| 30 | projectile | 弹射物实体/渲染 | `EntityArrow`/`EntityThrowable` | B | B | 可做；自定义命中/粒子要手写 |
| 31 | recipe | 合成/熔炼/酿造/高炉/烟熏/切石/锻造 JSON | `GameRegistry.addRecipe`/`FurnaceRecipes` | B | D | 合成/熔炼可做；其余类型 1.7.10 不存在 |
| 32 | specialentity | 船/矿车/箱船 | `EntityBoat`/`EntityMinecart` | B | C | 基础特殊实体可做；箱船/自定义类型难 |
| 33 | structure | 拼图/结构集/模板池 | `MapGenStructure`/`StructureComponent` | C | D | 无 NBT 模板/拼图系统；只能手写结构 |
| 34 | tab | 创造模式标签页 | `CreativeTabs` | A | A | 直接映射 |
| 35 | tool | 工具类型/盾牌/多功能工具/模型 | `ItemTool`/`ItemSword` | A | C | 基础工具容易；盾牌/多功能/自定义模型难 |
| 36 | villagerprofession | 职业 JSON、工作站点、交易 | `VillagerRegistry` | B | C | 职业/交易可做；工作站点/PoI 不存在 |
| 37 | villagertrade | 交易表 JSON/等级 | `MerchantRecipe`/`VillagerRegistry` | B | B | 可做；等级/解锁逻辑要手写 |

### 3.2 分级统计

**主模板口径**（基础生成能力）：

| 级别 | 数量 | 元素 |
|---|---:|---|
| A | 8 | armor, block, code, item, plant, procedure, tab, tool |
| B | 22 | achievement, attribute, biome, command, damagetype, dimension, enchantment, feature, fluid, gamerule, gui, itemextension, keybind, livingentity, overlay, particle, potion, potioneffect, projectile, specialentity, villagerprofession, villagertrade |
| C | 4 | loottable, painting, recipe, structure |
| D | 3 | armortrim, bannerpattern, function |

**完整功能口径**（官方 26.3 全部选项）：

| 级别 | 数量 | 元素 |
|---|---:|---|
| A | 2 | code, tab |
| B | 9 | attribute, command, enchantment, keybind, overlay, plant, potioneffect, projectile, villagertrade |
| C | 19 | achievement, armor, biome, block, damagetype, dimension, feature, fluid, gamerule, gui, item, itemextension, livingentity, particle, potion, procedure, specialentity, tool, villagerprofession |
| D | 7 | armortrim, bannerpattern, function, loottable, painting, recipe, structure |

### 3.3 需要拆开看的混合元素

这些元素不能用一个字母概括，实施时应拆成子功能：

| 元素 | A/B 子功能 | C 子功能 | D 子功能 |
|---|---|---|---|
| block | 基础方块、简单 blockstate、掉落 | 方块实体、库存、GUI、自定义渲染 | 1.21 数据组件、部分渲染类型 |
| item | 基础物品、食物、简单工具 | 库存/能力、自定义模型、音乐唱片 | 旗帜图案、数据组件 |
| tool | 镐/斧/剑/铲/锄/钓竿 | 盾牌、多功能工具、自定义模型 | 1.9+ 攻击机制 |
| armor | 四件套、基础属性 | 自定义盔甲模型、装备数据 | 纹饰 |
| biome | 基础群系、树木、简单生成 | 洞穴/下界分布、群系源、结构注入 | 多噪声源完整复刻 |
| dimension | WorldProvider、传送门、传送器 | 自定义天空盒、区块生成、维度 UI | 数据驱动维度类型 |
| recipe | 合成、熔炼、酿造 | 自定义机器模拟高炉/烟熏 | 切石/锻造/营火/1.13+ 配方类型 |
| potion | 基础药水、效果、酿造 | 喷溅/滞留/ tipped arrow | 1.9+ 药水箭头机制 |
| procedure | 流程/数学/实体/世界/方块基础块 | 库存/流体/能量/AI/网络 | 1.9+/1.13+/1.21 专属块 |
| trigger | 方块/实体/玩家/世界基础事件 | 进度/袭击/复杂交互 | 双持/不死图腾/攻击冷却 |

### 3.4 procedure 与 trigger 的真实成本

37 个元素只是“壳”；真正的工作量在 513 个 procedure 和 65 个 trigger：

- **procedure**：官方 26.3 的 513 个模板覆盖 1.21 的实体属性、数据组件、网络、粒子、声音、AI、维度、结构、进度、战利品等。1.7.10 生成器需要逐个改写或明确不支持。
  - 约 40 个流程/数学/逻辑/文本块：A；
  - 约 120 个方块/世界/物品基础块：A/B；
  - 约 250 个实体/库存/流体/能量/GUI/AI 块：B/C；
  - 约 100 个数据包/1.9+/1.21 专属块：C/D。
  - 以上是按模板名和 API 的粗略归类，实施前应逐条审计。
- **trigger**：65 个中大部分能映射到 1.7.10 的 `LivingHurtEvent`、`PlayerInteractEvent`、`BlockEvent`、`TickEvent` 等；但双持、不死图腾、攻击冷却、进度完成、袭击、发光树苗等是 1.9+/1.13+，只能 C/D。

**结论**：即使 37 个元素都能生成，procedure/trigger 的长尾也会让“完整 26.3 功能”变成多人年工程。

### 3.5 模板层面的分级

官方 `templates/` 的 164 个文件按目录分布如下（这是“模板/功能”层面的补充）：

| 模板组 | 数量 | 典型内容 | 1.7.10 对应/缺口 | 级别 |
|---|---:|---|---|---|
| `modbase` | 8 | 主类、`mcmod.info`、`pack.mcmeta`、声音、变量、创造标签 | 直接改写为 1.7.10 主类/`mcmod.info` | A/B |
| `elementinits` | 25 | blocks/items/entities/fluids/menus/particles/tabs 等注册代码 | `GameRegistry` 注册 | A/B |
| `json` | 39 | blockstate/model/loot/recipe/portal/spawn egg 等 JSON | 1.7.10 没有这些 JSON 系统；多数要转 Java | C/D |
| `txblock` | 20 | 方块纹理/模型 JSON | 需手写纹理注册/渲染 | B/C |
| 根目录 10 个 | 10 | code/command/procedure/tool/keybind/overlay/particle 等 Java 模板 | 直接改写 | A/B |
| `block`/`item`/`plant`/`armor` | 5/4/4/3 | 元素主体模板 | 1.7.10 `Block`/`Item`/`BlockBush`/`ItemArmor` | A/B |
| `biome`/`dimension`/`feature`/`fluid`/`gui`/`livingentity` | 5/6/3/5/6/5 | 复杂系统模板 | 需重写生命周期/渲染/GUI | B/C |
| `loottable`/`painting` | 1/1 | 数据驱动战利品/画变体 | 无完整对应 | D |
| `armortrim`/`bannerpattern` | 3/1 | 1.20+/1.8+ 系统 | 无对应 | D |
| `potion`/`projectile`/`specialentity`/`villagerprofession`/`itemextension` | 1/2/1/2/4 | 药水/弹射物/特殊实体/村民/物品扩展 | 基础可做，完整要模拟 | B/C |

> 模板数量的意义：`json` 的 39 个模板和 `txblock` 的 20 个模板是 1.7.10 迁移中“看起来只是资源、实际要重写渲染/数据系统”的主要部分。它们不能按 A 级“改改 JSON”估算。

---

## 4. 建议的 v0.1 范围

### 4.1 纳入

- 基础：mod 主类、`mcmod.info`、`build.gradle`、语言文件、创造标签页；
- 元素：block、item、tool、armor、plant、简单 recipe（合成/熔炼）、tab、code；
- 世界：简单矿脉/植被生成、基础 biome、基础 dimension + 传送门；
- 实体：livingentity、projectile、刷怪蛋；
- 交互：基础 GUI（容器/按钮）、keybind、overlay、基础 procedure/trigger；
- Mixin：只做 1–2 个真正需要的功能，用来验证 manifest/refmap/reobf 全链路。

### 4.2 暂缓/实验性

- C 级：loottable、painting、structure、复杂 recipe、自定义天空盒、跨 mod Mixin；
- 以“实验性开关”提供，默认关闭，失败时跳过并记录，不影响构建。

### 4.3 明确不支持

- D 级：armortrim、bannerpattern、function、完整 loot table、painting 变体、1.13+ recipe 类型、拼图结构；
- 运行时任意 Mixin、每个 mod shade Mixin、跨 mod 无声明注入。

### 4.4 验收标准

1. 新建 1.7.10 工作区能在 MCreator 2026.3 中打开并运行 `runClient`；
2. A 级元素生成后能编译、进游戏、注册、显示纹理；
3. 带 Mixin 的工作区在 **dev**、**reobf 后的生产 jar** 和 **专用服务器** 中都能生效；
4. 没有 Mixin 的工作区不会引入 loader 依赖；
5. 干净环境（无先前 `runClient`）能构建，不依赖 `mixins.srg` 的鸡生蛋；
6. 不修改 MCreator 原生 generator/模板；构建失败可定位到生成物。

---

## 5. 风险登记

| 风险 | 概率 | 影响 | 缓解 |
|---|---|---|---|
| P0：Java 25 无法运行 Gradle 4.4.1 | 已发生 | 阻断 | 外部 JDK 8 或升级 RFG/Gradle |
| P1：工作区没有 `.git`，无法按规范提交 | 已确认 | 过程不合规 | 开发前 `git init` 或接入现有仓库并创建 `plugin-branch-2026.3` |
| P0：refmap/reobf 在干净构建失败 | 高 | 生产 jar Mixin 不生效 | 预生成 srg、CI 构建测试、检查 jar 内 refmap |
| P1：loader 版本碎片化（0.7/0.8） | 高 | 用户装错 loader 崩溃 | 明确依赖、启动检查、legacy 模式 |
| P1：1.7.10 缺数据驱动系统 | 已确定 | C/D 功能无法完整复刻 | 收缩范围，代码模拟，默认关闭 |
| P1：跨 mod Mixin 兼容性 | 中 | 整合包崩溃 | v1 不支持；后续显式 opt-in |
| P2：资源/模型/渲染工作量大 | 高 | 进度拖延 | A 级先用程序化/简单模型 |
| P2：许可证合规 | 中 | 分发风险 | 优先 UniMixins；GTNHMixins 单独依赖并合规 |
| P2：性能/热路径注入 | 中 | 卡顿 | 限制注入点，MixinExtras，基准测试 |

---

## 6. 最终判定

**有条件 GO。**

必须同时满足以下条件，才建议进入开发：

1. **先解决 P0 构建链**：要么接受“外部 JDK 8 + 隐藏偏好”的规范外前置条件，要么把 data_table 改为 RFG 2.0.6 + Gradle 8.8 + JDK 21；两者都需要用户明确确认。
2. **范围锁定在 A/B**：C 级只做实验性，D 级明确不支持；不以“完整 26.3 功能”为 v1 验收标准。
3. **Mixin 只做少量、可测试的注入**：UniMixins/GTNHMixins 0.8.5，独立 loader 依赖，不 shade；生产 refmap 必须过。
4. **先做 2–3 周技术验证**：一个最小 1.7.10 工作区 + 一个 block + 一个 Mixin + 一次 reobf 构建；通过后再写生成器骨架。

如果以上条件无法满足，尤其是 P0 构建链不能改，那么**“在 MCreator 2026.3 中按 data_table 原样开发 1.7.10 生成器”应判定为不可行**；更合理的替代是维护一个独立的 1.7.10 旧版生成器/构建工具，而不是把它硬塞进 2026.3 的 Java 25 构建链。

---

## 附录 A：关键证据

- MCreator 2026.3 JDK：`apps/MCreator20263/jdk/release` → `JAVA_VERSION="25.0.5.1"`。
- `caches/analysis/MCreator-master-src/MCreator-master/src/main/java/net/mcreator/gradle/GradleUtils.java:66-93`：`configureLauncher` 使用 `getJavaHome()`，并 `launcher.setJavaHome(...)`。
- 同文件 `:95-109`：默认返回 `System.getProperty("java.home")`；只有 `PreferencesManager.PREFERENCES.hidden.java_home` 可覆盖，且路径必须包含 `/bin/java`。
- `caches/analysis/MCreator-master-src/MCreator-master/src/main/java/net/mcreator/generator/Generator.java:696`：使用 `GradleConnector.newConnector().forProjectDirectory(...)`。
- 实测日志：`caches/analysis/g441-java25.log.err`（native-platform 失败）、`caches/analysis/g441-java25-nonative.log.err`（无法解析 Java 25 版本）。
- FML：`caches/analysis/MinecraftForge/MinecraftForge-1.7.10/fml/src/main/java/cpw/mods/fml/relauncher/CoreModManager.java`，第 336 行 `TweakClass`，第 340 行 `TweakOrder`，第 342 行 `handleCascadingTweak`，第 361 行 `FMLCorePlugin`，第 372 行 `FMLCorePluginContainsFMLMod`。
- 1.7.10 API：`.../src/main/java/net/minecraftforge/fluids/IFluidHandler.java`、`IFluidContainerItem.java`、`FluidTank.java` 存在；无 `IItemHandler.java`、无 `Capability*.java`。
- 官方 26.3：`neoforge-26.3/mixin.fragment.yaml`、`templates/modbase/mixin.json.ftl`、`templates/modbase/neoforge.mods.toml.ftl`；37 个 definition、513 个 procedure、65 个 trigger。

## 附录 B：外部资料

- SpongeMixins 接入配方：<https://github.com/TimeConqueror/SpongeMixins>
- GTNHMixins：<https://github.com/GTNewHorizons/GTNHMixins>
- UniMixins：<https://github.com/LegacyModdingMC/UniMixins>
- UniMixins 开发者用法：<https://github.com/LegacyModdingMC/UniMixins/blob/master/docs/developer-usage.md>
- GTNH 1.7.10 ExampleMod：<https://github.com/GTNewHorizons/ExampleMod1.7.10>
- 1.7.10 Mixin loader 对比：<https://github.com/LegacyModdingMC/wiki/blob/master/docs/comparison-of-1.7.10-mixin-loaders.md>
- RetroFuturaGradle：<https://github.com/GTNewHorizons/RetroFuturaGradle>
- MCreator：<https://mcreator.net/>
