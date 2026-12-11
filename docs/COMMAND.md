# 墨盒 · 指挥文件（COMMAND.md）

> 给接续的 AI / 给压缩后的自己。
> **维护规则：每次改动代码或决策，必须同步更新本文件的改动台账和下一步。**

---

## 0. 一分钟交接

- **项目**：墨盒（MoHe），本地优先 AI 协作空间，Flutter 一套代码出 Android/iOS/桌面。
- **技术栈**：Flutter stable + Dart 3.4+，纯自研，**不基于任何现有项目改造**。
- **视觉**：液态玻璃，纯代码绘制；M1 用 BackdropFilter 背景模糊，M2 加自定义 fragment shader。
- **仓库**：https://github.com/qiuchen520/mohe ，分支 `master`，公开，AGPL-3.0，**不收费**。
- **当前阶段**：M1 骨架完成，CI 出 APK 待真机确认。
- **历史**：`archive/rikkahub-fork` 分支保留了旧方案（已废弃，不再维护）。

## 1. 铁律

| # | 规则 |
|---|---|
| 1 | 优先级：**功能 > 可靠 > 美** |
| 2 | **品牌引用只允许出现在 README**；UI 文案、代码注释、命名里不得出现"参考/致敬/仿某某" |
| 3 | 不上架 App Store；iOS 走 IPA/侧载，附安装说明 |
| 4 | BYOK：用户自带 API Key，本地加密，不经第三方服务器 |
| 5 | 配置驱动：会变的值集中在 `lib/config/`，组件不写死数值 |
| 6 | 改一处全局生效：如果一个改动要动 2 个以上文件，视为架构不合格 |
| 7 | 应用名只来自 `AppStrings.appName`；"聊天盒"等暂名不得写死进类名/资源键/包名 |
| 8 | 手势唯一仲裁：热区集中声明，组件不各自抢手势 |
| 9 | 状态组件（空/加载/错误）也必须玻璃化，禁止裸 Material 弹窗 |
| 10 | 无障碍：系统"减少动态效果"直接映射降级档；关动效不减功能 |

## 2. 环境事实

| 事实 | 对策 |
|---|---|
| 本机是 Android 手机（7.6G 内存），**没有 Flutter SDK** | 本地只写代码；构建全部走 GitHub Actions |
| `git` 直连 github.com 会 TLS 中断 | 加 `-c http.version=HTTP/1.1`；tarball 走 codeload |
| 公开仓库 Actions 免费 | Android APK + Web 两个 job |
| 用户 token 曾在聊天中暴露 | 已提醒吊销；**禁止写入任何文件** |

## 3. 改动台账

### 3.1 路线切换（本次）

| 项目 | 变化 | 原因 |
|---|---|---|
| 架构 | 不再 fork 改造，从零写 Flutter | 用户决定 |
| 旧仓库内容 | 全部删除，存 `archive/rikkahub-fork` 分支 | 可回退 |
| 新增 `pubspec.yaml` / `analysis_options.yaml` | Flutter 工程 | — |
| `lib/config/` 6 个文件 | tokens / app_strings / degrade / animations / navigation / menu_config | 单一数据源 |
| `lib/ui/` 4 个文件 | glass（BackdropFilter 玻璃）/ hamburger / buttons / app_input | 组件层 |
| `lib/screens/` 3 个文件 | splash / login（含 authenticating）/ home | 页面 |
| `lib/app.dart` | 状态机 Splash→Login→Authenticating→Ready、汉堡中央→左上角、配置驱动菜单 | 主壳 |
| `lib/main.dart` | 入口 | — |
| `.github/workflows/flutter.yml` | Android APK + Web 预览两个 job | CI |
| `LICENSE` | AGPL-3.0（含全文链接） | 许可 |

### 3.2 上一版 Flutter 修过的坑（别再犯）

| 问题 | 原因 | 修法 |
|---|---|---|
| 菜单显示原始 key（`menu_rooms`） | 直接把配置 key 当文案渲染 | 一律 `strings.resolve(key)` |
| 玻璃变成白色板子 | tint 自带 alpha 被 `copyWith(alpha)` 覆盖 | 用 `Color.withValues(alpha:)` 时基于原色 |
| "正在准备"压在加载球上 | 文字和球都在 Center | 文字加 top padding，球保持中心 |
| 标题被汉堡遮住 | 顶部留白不足 | 主页 top padding 76–88 |

## 4. 功能 → 位置地图

| 想做 | 改哪 |
|---|---|
| 改主色/圆角/模糊/透明度 | `lib/config/tokens.dart` |
| 改文案/应用名 | `lib/config/app_strings.dart`（`_labels` 是 key→文案表） |
| 加菜单项/菜单页 | `lib/config/menu_config.dart` 数组加一项 |
| 加页面 | `lib/config/navigation.dart` 加枚举 + `lib/screens/` 加文件 |
| 调降级策略 | `lib/config/degrade.dart` |
| 调动画时长 | `lib/config/animations.dart` |
| 玻璃质感 | `lib/ui/glass.dart` |
| 汉堡/加载球 morph | `lib/ui/hamburger.dart` |
| 状态机 | `lib/app.dart` |

## 5. 下一步

- [ ] CI 出 APK，真机确认 M1（登录 morph、汉堡位置、玻璃观感）
- [ ] M2：自定义 fragment shader（`shaders/liquid_glass.frag` + `FragmentProgram`），加折射/色散/噪点/触摸光斑
- [ ] M3：i 字面板（分裂圆球 + 粘连）、胖胶囊页签、二级/三级页、流体返回键
- [ ] M4：房间数据模型 + 本地存储（sqflite/Isar）+ 模型配置 + 导出导入
- [ ] M5：iOS/桌面打包与侧载说明

## 6. 已知风险

| 风险 | 状态 |
|---|---|
| 本机无法编译验证 | 依赖 CI，错误靠日志迭代 |
| Fragment shader 在低端机掉帧 | 已有三档降级；M2 落地时按 profile 关闭 |
| BackdropFilter 在部分机型成本高 | 列表项后续改静态玻璃贴图 |
| 未接真实数据 | M4 接入 |

## 7. 文档索引

| 文件 | 内容 |
|---|---|
| 本文 | 铁律、台账、功能地图、下一步 |
| `README.md` | 对外介绍、构建命令、路线 |
