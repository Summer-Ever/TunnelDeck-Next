# TunnelDeck

**本地优先的 Cloudflare Tunnel 可视化管理工具** —— Windows 桌面应用，基于 Flutter + [ForUI](https://forui.dev)。

TunnelDeck 把散落在 `~/.cloudflared` 下的配置文件、隧道与路由集中到一个界面里管理，并负责 cloudflared 进程的启停与状态跟踪。所有数据保存在本机，不依赖任何自建后端服务。

## 功能

- **隧道总览**：列出本地隧道、运行状态、运行时长、连接数与域名映射；自动导入 `~/.cloudflared` 下的 `*.yml` 配置。
- **创建 / 编辑隧道**：表单化配置域名路由（hostname + service），可选自动创建 DNS 记录，失败时回滚云端隧道。
- **进程管理**：启动 / 停止 / 自启隧道，实时采集运行时长、PID 与远程连接数；识别并提示不受管理的外部 cloudflared 进程。
- **运行时管理**：自动检测 cloudflared（bundled / 用户目录 / PATH），支持从 GitHub Releases 下载安装，以及 `cloudflared tunnel login` 登录状态展示。
- **日志与信息**：按隧道查看运行日志，支持暂停 / 继续、复制、清空。
- **系统集成**：系统托盘、关闭到托盘、开机自启、单实例（唤醒已有窗口）、自绘标题栏与 Snap Layouts、用户级安装 / 卸载（Inno Setup）。
- **外观**：明暗主题跟随系统并可手动切换；UI 缩放 80–150%、字体缩放 80–200%、内容密度三档独立调节。
- **本地化**：内置简体中文与英文。

## 技术栈

- Flutter（Windows 桌面）+ Dart 3
- ForUI（唯一 UI 设计系统，语义化设计 Token，Lucide 图标）
- 状态管理：`ChangeNotifier` + `InheritedNotifier`（无第三方状态库）
- 系统能力（进程 / 托盘 / 窗口 / 自启动 / 注册表 / 安装）全部经接口注入，测试使用 fake，不触碰真实系统

## 目录结构

```
lib/
  app/        页面、对话框、外壳与托盘协调
  core/       模型、存储、进程网关、cloudflared 运行时、TunnelManager、系统服务
  design/     设计 Token 与主题
  l10n/       ARB 本地化资源与生成代码
windows/      Windows runner 与 Inno Setup 安装脚本
docs/         假设清单与测试报告
test/         单元 / 组件测试
```

## 构建与运行

前置：Flutter stable（Dart ≥ 3.14）、Visual Studio 2022（C++ 桌面开发工作负载）。

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test --concurrency=1
flutter build windows --release
```

> 提示：若工程位于非 ASCII 路径下，CMake 可能构建失败，可用 `subst` 映射到纯英文盘符后再构建。

安装包：使用 Inno Setup 编译 `windows/installer/tunneldeck.iss`（用户级安装，无需管理员权限）。

## 数据位置

- 用户数据：`%APPDATA%\TunnelDeck`（设置、隧道 yml、日志）
- cloudflared 凭据与证书：`~/.cloudflared`
- 卸载时保留上述用户数据，仅在设置页手动「清理数据」才会删除。

## 文档

- [功能假设清单](docs/ASSUMPTIONS.md)
- [测试与交付报告](docs/TEST_REPORT.md)

## 说明

本项目为 TunnelDeck 的重制版（全新架构与 UI 实现）。Cloudflare、cloudflared 为 Cloudflare, Inc. 的商标，本项目与其无隶属关系。
