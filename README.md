# 墨盒 MoHe

本地优先的 AI 协作空间。一套 Flutter 代码，目标覆盖 Android / iOS / 桌面。

> 视觉核心：纯代码绘制的液态玻璃界面（背景模糊 + 边缘高光 + 后续 shader 折射），不使用系统默认外观。

## 现在能跑什么

- Splash → 输入网名 → 主色按钮 → 加载球 → 蓝底白三横飞到左上角 → 占位房间列表
- 左上角汉堡可点开玻璃下拉菜单（内容由 `lib/config/menu_config.dart` 驱动）
- 深色/浅色两套玻璃参数

## 开发

需要 Flutter stable 与 Android SDK / Xcode / 桌面工具链。

```bash
flutter pub get
flutter analyze
flutter run                 # 连真机
flutter build apk --debug   # 出 APK
flutter build web --release # 出网页预览
```

CI 见 `.github/workflows/flutter.yml`：推 `master` 自动出 APK 与网页产物。

## 目录

```
lib/
├─ config/     # 10 个单一数据源：令牌/文案/降级/动画/导航/菜单
├─ ui/         # 玻璃组件：GlassSurface / Hamburger / Buttons / Input
├─ screens/    # splash / login / home
└─ app.dart    # 状态机与全局汉堡
```

## 路线

| 阶段 | 内容 |
|---|---|
| M1 | 骨架：登录 morph、左上角汉堡、占位列表（已完成，待真机确认） |
| M2 | 玻璃升级：Haze 等价的背景采样 + 自定义 fragment shader（折射/色散/噪点/触摸光斑） |
| M3 | i 字面板、分裂圆球、二级/三级页、流体返回键 |
| M4 | 房间与本地存储、模型配置、导出导入 |
| M5 | iOS / 桌面打包 |

## 许可

AGPL-3.0，见 `LICENSE`。分发或提供网络服务时必须同样公开源码。
