# 墨盒 MoHe

跨平台的 AI 对话客户端：一套代码，目标覆盖 Android / iOS / 桌面。

> 当前状态：**P0 阶段**。基于 [RikkaHub](https://github.com/rikkahub/rikkahub)（AGPL-3.0）改造，正在把 UI 换成墨盒自己的设计。

## 这是什么

墨盒是一个聊天客户端。模型调用走**你自己的 API Key**（OpenAI / Anthropic / Google 等兼容接口），墨盒不内置模型、不收集你的对话。

## 与 RikkaHub 的关系

墨盒 fork 自 [RikkaHub](https://github.com/rikkahub/rikkahub)，遵照原项目的 **AGPL-3.0** 许可。上游版权归原作者及其贡献者所有；墨盒的改动同样以 AGPL-3.0 发布。

- 上游仓库：https://github.com/rikkahub/rikkahub
- 许可证：[AGPL-3.0](LICENSE)

## 开发

需要 JDK 21 与 Android SDK。

```bash
./gradlew assembleGithubDebug   # 构建 debug APK
./gradlew test                  # 单元测试
./gradlew spotlessApply         # 格式化
```

CI 见 [`.github/workflows/build.yml`](.github/workflows/build.yml)：公开仓库的 GitHub Actions 免费，推送到 `master` 会自动出包。

## 路线

| 阶段 | 内容 |
|---|---|
| P0 | 改包名/应用名、去 Firebase、CI 跑通 |
| P1 | 墨盒设计系统（主题/字体/图标）、重做核心页面 |
| P2 | 内核 KMP 化（网络层换 Ktor、Room/DataStore 上 KMP） |
| P3 | Compose Multiplatform 出 iOS + 桌面 |
| P4 | 发布（APK / 桌面包 / TestFlight） |

## 许可

[GNU Affero General Public License v3.0](LICENSE)。分发或提供网络服务时必须同样以 AGPL-3.0 公开源码。
