# 墨盒 · 指挥文件（COMMAND.md）

> **给接续的 AI / 给压缩后的自己 / 给未来的开发者**。
> 读完这一份就能接管项目，不需要翻聊天记录。
> **维护规则：每次改动代码或决策，必须同步更新本文件的"改动台账"和"下一步"。**

---

## 0. 一分钟交接摘要

- **项目**：墨盒（MoHe），Android 优先的本地优先 AI 协作空间，视觉核心是**纯代码渲染的液态玻璃**。
- **地基**：fork 自 [rikkahub/rikkahub](https://github.com/rikkahub/rikkahub)（AGPL-3.0），保留其引擎（provider/Room/设置/工具/导出），**新增 `liquidui` + `shell` 两个模块承载新 UI**。
- **仓库**：https://github.com/qiuchen520/mohe ，主分支 `master`，公开仓库，AGPL-3.0，**不收费**。
- **当前阶段**：阶段 1（配置层）已完成并推送；阶段 2（MVP）未开始。
- **唯一阻塞**：CI 需绿灯（构建产物 = debug APK artifact）。

---

## 1. 铁律（违反即返工）

| # | 规则 | 说明 |
|---|---|---|
| 1 | 优先级：**功能 > 可靠 > 美** | 任何玻璃效果导致低端机掉帧/入口难找/误触，必须降级或移除 |
| 2 | **不上架 App Store** | iOS 走 IPA/源码侧载（AltStore/Sideloadly），AGPL 与 Apple 条款冲突因此不存在 |
| 3 | **BYOK** | 用户自带 API Key，本地加密存储，不经过任何第三方服务器 |
| 4 | **配置驱动** | 所有会变的值集中在 10 个配置文件；组件只消费配置，禁止魔法数字 |
| 5 | **改一处全局生效** | 若某改动需要改 2 个以上文件，视为架构不合格 |
| 6 | **命名** | "聊天盒" 只是暂名，禁止写死进包名/类名/资源键/常量；应用名只能来自 `AppStrings.appName` |
| 7 | **公开文案克制** | 不写"安卓版 Aru"，不贬低苹果，不承诺"完全离线 AI"，不承诺未实现功能 |
| 8 | **手势唯一仲裁** | 所有热区按 `GesturePriority` 注册，禁止各组件抢手势 |
| 9 | **状态组件玻璃化** | 禁止裸 Material 弹窗/Toast 默认样式/AlertDialog 默认外观 |
| 10 | **无障碍** | 系统"减少动态效果"直接映射降级档；关动效不减功能；所有可点控件有内容描述 |
| 11 | **品牌引用只在介绍文件** | README/介绍文档可写来源归属（AGPL 要求）；**UI 文案、代码注释、命名里禁止出现"参考/致敬/仿某某"**，CI 有守卫扫描 `liquidui/ shell/ demo/` |

---

## 2. 仓库与环境事实（踩过的坑，别重复踩）

| 事实 | 说明 / 对策 |
|---|---|
| 本机是 **Android 手机 proot Ubuntu**，内存 7.6G（可用 ~3.5G） | **不能本地编译**（`gradle.properties` 要 `-Xmx8g`）。所有构建走 GitHub Actions |
| `git clone github.com` 直连会 **GnuTLS -110 中断** | 加 `-c http.version=HTTP/1.1` 即可；或走 `codeload.github.com` 下 tarball |
| `ghfast.top` 镜像不可用 | 别再用 |
| 公开仓库 GitHub Actions **标准 runner 免费不限量**，含 macOS | 本次不需要 macOS（先 Android） |
| 上游 CI 依赖 secrets（signing/PLAY） | 已删除 `release.yml`、`daily-build.yml`，自建 `build.yml` |
| `:web` 模块 `preBuild` 会跑 `pnpm run build` | CI 必须先装 Node 22 + pnpm 11 并 `pnpm install --frozen-lockfile` |
| 上游需要 `google-services.json` | 已删 Firebase，不再需要 |
| 用户提供过的 GitHub token **已在聊天中暴露** | 必须吊销重发；**禁止写进任何文件**；本文档不记录 token |
| 参考包许可（已核实） | rikkahub 上游 = AGPL；ai-virtual-phone = AGPL/CC0 自相矛盾（不抄代码）；SullyOS = 禁商用（只读设计）；moraine = CC0（可用） |

---

## 3. 改动台账（逐条，可直接审查）

### 3.1 提交 `3c7aed4` — P0：改名 + 去 Firebase + CI

| 文件 | 原值 → 新值 | 原因 |
|---|---|---|
| `build.gradle.kts` | 删除 `alias(libs.plugins.google.services)`、`alias(libs.plugins.firebase.crashlytics)`（`apply false` 两行） | 无 google-services.json，任何构建必挂 |
| `app/build.gradle.kts` | 删除 `google.services`、`firebase.crashlytics` 插件 | 同上 |
| `app/build.gradle.kts` | `applicationId` `me.rerere.rikkahub` → **`com.mohe.app`** | 品牌化；包名上架后不可改 |
| `app/build.gradle.kts` | `versionCode` 201 → **1**；`versionName` `3.3.4` → **`0.1.0`** | 墨盒自管版本 |
| `app/build.gradle.kts` | 删除 3 行 Firebase 依赖（bom/analytics/crashlytics） | 去 Firebase |
| `app/.../di/AppModule.kt` | 删除 3 个 `com.google.firebase.*` import；删除 `single { Firebase.crashlytics }`、`single { Firebase.analytics }` | 同上 |
| `app/.../ui/pages/chat/ChatVM.kt` | 删除 `FirebaseAnalytics` import、构造参数 `analytics`、5 处 `analytics.logEvent(...)` | 同上 |
| `gradle/libs.versions.toml` | 删除 8 行（firebase/google-services 的 version、library、plugin 条目） | 清依赖目录 |
| `app/src/main/res/values*/strings.xml`（9 个语言） | `app_name` `RikkaHub` → **`墨盒`** | 应用名 |
| `.github/workflows/release.yml`、`daily-build.yml` | **删除** | 依赖上游 secrets，fork 后必失败 |
| `README_ZH_CN.md`、`README_ZH_TW.md` | **删除** | 品牌混淆 |
| `README.md` | **重写**：墨盒介绍 + 上游归属 + AGPL + 构建命令 + 路线 | 交代 fork 关系（AGPL 要求） |
| `.github/workflows/build.yml` | **新增**：JDK21(jetbrains) + pnpm11 + Node22 + `pnpm install --frozen-lockfile` + `./gradlew assembleGithubDebug` + 上传 APK | CI 出包 |

### 3.2 提交 `04c248a` — CI 修复

| 文件 | 改动 | 原因 |
|---|---|---|
| `.github/workflows/build.yml` | 增加 `pnpm/action-setup@v4`（version 11）、`setup-node@v4`（22，cache pnpm）、`web-ui` 下 `pnpm install --frozen-lockfile` | `:web:buildWebUi` 直接调 `pnpm`，runner 没有 |

### 3.3 提交 `886d6e7` — 配置层

| 文件 | 改动 | 原因 |
|---|---|---|
| `settings.gradle.kts` | 新增 `include(":liquidui")` | 新模块 |
| `liquidui/build.gradle.kts` | 新增（`rikkahub.android.library`，namespace `com.mohe.liquidui`） | 新模块 |
| `liquidui/.../config/LiquidGlassTokens.kt` | 新增：主蓝 `#2F80FF`、圆角、模糊、折射、色散、噪点、高光、透明度、深浅色反色阈值 | 视觉 SSOT |
| `liquidui/.../config/GlassTheme.kt` | 新增：LIGHT/DARK/FOLLOW_SYSTEM + 按主题解析材质 | 组件不判断深浅 |
| `liquidui/.../config/DegradeConfig.kt` | 新增：HIGH/MID/LOW 三档 + `resolve()` 自动降档 | 降级 SSOT |
| `liquidui/.../config/AnimationSpec.kt` | 新增：全部时长 + 4 组 spring | 动画 SSOT |
| `liquidui/.../config/InteractionSpec.kt` | 新增：按压/高光/触觉 | 点击反馈 SSOT |
| `liquidui/.../config/GesturePriority.kt` | 新增：优先级枚举 + `zones` 热区表 | 手势仲裁 SSOT |
| `liquidui/.../config/NavigationGraph.kt` | 新增：`Route`（level 0/1/2）+ `NavigationGraph` | 导航 SSOT |
| `liquidui/.../config/MenuConfig.kt` | 新增：`pages: List<MenuPageSpec>` 声明式菜单 | 加页只改一项 |
| `liquidui/.../config/ComposerPanelConfig.kt` | 新增：输入面板分页声明式 | 加分类只改一项 |
| `liquidui/.../config/AppStrings.kt` | 新增：应用名/文案 | 文案 SSOT |
| `app/.../di/ViewModelModule.kt` | 删除 `analytics = get(),`（ChatVM 构造参数已删） | 修编译错误 |

> 注意：`liquidui` 当前是**纯 Kotlin**（无 Compose 依赖），颜色用 ARGB `Long`、尺寸用 `Float`（dp）。加组件时再给模块加 compose 依赖。

### 3.4 提交（阶段 2 第一批）— Compose 主题 / 玻璃基座 / 登录 morph / demo APK

| 文件 | 改动 | 原因 |
|---|---|---|
| `gradle/libs.versions.toml` | 新增 `androidx-foundation` 别名 | 新模块需要 foundation |
| `liquidui/build.gradle.kts` | 改用 `rikkahub.android.library.compose` + compose BOM/ui/foundation/material3 | 组件层需要 Compose |
| `liquidui/theme/MoheTheme.kt` | 新增：tokens → MaterialTheme + 4 个 CompositionLocal（GlassTheme/Tokens/Degrade/Strings） | 唯一主题入口 |
| `liquidui/glass/LiquidGlassSurface.kt` | 新增：半透明渐变 + 边缘高光 + 阴影 + 圆角（M2 接 Haze/AGSL） | 玻璃基座 |
| `liquidui/component/LiquidGlassButton.kt` | 新增：玻璃按钮 + 主色药丸按钮（按压缩放） | 组件层 |
| `liquidui/component/LiquidGlassInput.kt` | 新增：药丸玻璃输入框 | 组件层 |
| `liquidui/component/GlobalHamburgerButton.kt` | 新增：左上角汉堡 + 三横 Glyph | 全局入口 |
| `shell/build.gradle.kts`、`shell/.../MoheRoot.kt` | 新增：`AppPhase` 状态机、汉堡飞行（中央→左上角）、占位下拉面板（MenuConfig 驱动） | 状态机 |
| `shell/.../AuthFlow.kt` | 新增：Splash / Login / Authenticating 三段 | 登录 morph |
| `shell/.../pages/HomePage.kt` | 新增：占位房间列表（M6 接 Room） | 主页 |
| `demo/build.gradle.kts`、`demo/.../MainActivity.kt`、manifest、res | 新增独立 demo 应用（`com.mohe.demo`），只挂 `MoheRoot` | 真机验收，不碰上游 app |
| `settings.gradle.kts` | 新增 `:shell`、`:demo` | 模块注册 |
| `.github/workflows/build.yml` | 构建 `:demo:assembleDebug` + 上传 `mohe-ui-demo-apk` | 出可安装 APK |

> 说明：M1 的玻璃是"静态玻璃"（渐变+高光+阴影），Haze 背景采样与 AGSL 折射在 M2 接入，调用方不变。

### 3.5 提交 `f5aeb06` — 修复 + CI 绿

| 文件 | 改动 | 原因 |
|---|---|---|
| `liquidui/config/NavigationGraph.kt` | `menuPages` 改为从 `MenuConfig` 条目录取 route 去重 | 编译错误：`MenuPageSpec` 没有 `route` 字段 |
| `.github/workflows/build.yml` | 新增品牌守卫步骤（扫描 `liquidui/ shell/ demo/` 是否出现上游品牌） | CI 强制执行铁律 #11 |

> **CI 结果**：`48558985528` **success**，产出两个 artifact：`mohe-debug-apk`（170.8MB，含完整 app）与 `mohe-ui-demo-apk`（12.1MB，UI 演示壳）。

---

## 4. 功能 → 实现位置地图

| 想实现 | 位置 | 备注 |
|---|---|---|
| 改主色/圆角/玻璃质感 | `liquidui/config/LiquidGlassTokens.kt` | 深浅色分字段 |
| 新增一种主题 | `liquidui/config/GlassTheme.kt` | 加 `GlassThemeSpec` |
| 调低端策略 | `liquidui/config/DegradeConfig.kt` | 三档 Profile |
| 调动画时长/手感 | `liquidui/config/AnimationSpec.kt`（`AnimationTokens`/`Springs`） | |
| 点击反馈 | `liquidui/config/InteractionSpec.kt` | |
| 手势冲突 | `liquidui/config/GesturePriority.kt` | 只走 `wins()` |
| 加页面 | `NavigationGraph.Route` + `shell/pages/` | level 决定二级/三级 |
| 加 i 面板菜单页 | `liquidui/config/MenuConfig.kt` | 数组加一项 |
| 加输入面板分类 | `liquidui/config/ComposerPanelConfig.kt` | 数组加一项 |
| 改应用名/文案 | `liquidui/config/AppStrings.kt` + `res/values/strings.xml` | 两处要一致 |
| 玻璃渲染（待做） | `liquidui/glass/` | Haze 采样 + AGSL |
| 组件（待做） | `liquidui/component/` | 17 个组件见 v0.3 规格 |
| 状态机/路由（待做） | `shell/MoheRoot.kt`、`RouteStack.kt` | |
| 登录 morph（待做） | `shell/AuthFlow.kt` | |
| 全局汉堡/面板/灵动岛（待做） | `shell/GlobalChrome.kt` | |

---

## 5. 关键设计事实

- **视觉**：Haze 负责背景采样模糊打底，AGSL 负责边缘折射、RGB 色散、噪点、边缘高光、触摸光斑；阴影+裁剪最外层。
- **AGSL 版本**：API 33+ 完整；27–32 用 RenderEffect 近似（无 shader）；26 走 LOW 档。
- **状态机**：`Splash → Login → Authenticating → Ready`；`Chrome: Idle/Splitting/MenuOpen/Closing`；`Island: Idle/TaskPreview/Expanded`；`Composer: Collapsed/PanelOpen/Keyboard`。
- **层级**：level 0 根 / level 1 二级（菜单进入）/ level 2 三级（二级页内按钮）。
- **登录只走一次**（本地持久化标记），之后直接 Ready。
- **房间 = Assistant 轻封装**；多会话标签复用 Conversation；短暂模式需新增标记字段（不写长期记忆）。
- **性能**：只有面板/灵动岛/返回键跑实时 shader；列表用静态玻璃贴图；快滚降采样。
- **量化底线**：低档下核心任务（发消息/切房间/配模型/导出/返回）≤3 步，无 >300ms 动画阻塞交互。

---

## 6. 构建与 CI 手册

```bash
# CI（推 master 自动触发）
# 产物：Actions → 最新 run → Artifacts → mohe-debug-apk
```

- 工作流：`.github/workflows/build.yml`
- 顺序：checkout → JDK21(jetbrains) → pnpm11 → node22(cache pnpm) → `web-ui/pnpm install --frozen-lockfile` → Gradle setup → `./gradlew assembleGithubDebug` → 上传 `app/build/outputs/apk/github/debug/*.apk`
- 失败排查顺序：① pnpm 缺失 → 检查三个 setup 步骤；② `No parameter with name 'x'` → 改了构造参数要同步 DI/调用点；③ `google-services` → 已删，别加回；④ spotless `ratchetFrom("origin/master")` → 浅克隆时注意。
- 本地**不要**尝试整包构建。

---

## 7. 下一步（按顺序做，做完打勾并更新本文档）

### 阶段 2：MVP（当前）
- [x] CI 绿灯（基线：能出 APK artifact）
- [x] `liquidui` 加 Compose 依赖 + `MoheTheme`（把 tokens 映射成 Compose Color/Typography/Shape）
- [x] `liquidui/glass/LiquidGlassSurface`（Haze 打底 + 阴影 + 圆角）
- [x] `liquidui/component/LiquidGlassButton`、`LiquidGlassInput`
- [x] `shell/MoheRoot` 状态机 + `AuthFlow`（Splash → 登录 → 加载球 → 左上角汉堡）
- [x] `shell/pages/Home`（房间/会话列表占位数据）
- [ ] `shell/pages/Chat`（占位）
- [x] 独立 demo 应用模块（`com.mohe.demo`）出 APK，供真机验收
- [ ] 接真数据：Room 房间表 + 会话 + API Key 配置 + 导出

### 阶段 3：视觉增强
- [ ] `SplitMorphMenuPanel`（圆球分裂 + i 面板）
- [ ] `PillPageIndicator`（胖胶囊）
- [ ] `DynamicIslandBar`（Hello 描边 / 多任务滑动 / 音乐扩展）
- [ ] `ComposerBar` + `ComposerFunctionPanel`
- [ ] `YinYangFluidBackButton`（局部流体 + 自动反色）
- [ ] 全局点击动效层
- [ ] `FirstRunCoachMarks` 首次引导（只出现一次，可跳过）

### 阶段 4：打磨与侧载
- [ ] `LiquidGlassEmptyState/LoadingState/ErrorState`
- [ ] 导出/导入流程页 + 换设备恢复说明
- [ ] `PerfOverlay` 隐藏性能面板（连点版本号开启）
- [ ] 无障碍内容描述全量补齐 + 系统减少动效映射验证
- [ ] 深色模式边界可见性复检

---

## 8. 已知风险 / 待办

| 风险 | 状态 |
|---|---|
| CI 尚未验证绿灯 | 最新 run 进行中 |
| 用户 token 暴露 | **需用户吊销重发**，文档不记录 |
| AGSL 中端机掉帧 | 待真机验证；已有降级预案 |
| 房间/短暂模式是新数据模型 | 需 Room v34→v35 migration |
| 上游持续更新 | 墨盒改动集中在 `liquidui`+`shell`，`app` 只加挂载点，便于合并 |
| `liquidui` 目前无 Compose 依赖 | 加组件时需要补 compose BOM/material3 依赖 |

---

## 9. 文档索引

| 文件 | 内容 |
|---|---|
| `docs/COMMAND.md`（本文） | 指挥文件：铁律、改动台账、功能地图、下一步 |
| 磁盘 `墨盒-工程规格-v0.3.md` | 手势表、状态机、组件清单、降级档位、动画表、改动指南 |
| 磁盘 `墨盒-液态玻璃UI实现计划-v0.2.md` | 整合版 UI 落地映射（模块、里程碑） |
| 磁盘 `墨盒-技术方案与路线图-v0.2.md` | 总体技术路线、许可格局、M1–M6 |
| 上游 `AGENTS.md` | 上游代码约定（设计语言、模块结构、i18n） |
| 上游 `docs/references/chat-generation-pipeline.md` | 聊天生成链路（接真数据时必读） |

---

## 10. 维护规则

1. 任何代码改动 → 更新 §3 改动台账（文件 / 原值 → 新值 / 原因）。
2. 任何决策变更 → 更新 §1 铁律或 §5 设计事实。
3. 完成一项任务 → 更新 §7 勾选，并补下一项。
4. 遇到新坑（构建/环境/许可）→ 写进 §2 或 §6。
5. 本文档随代码提交，**不要**写 token、密钥、私人信息。
