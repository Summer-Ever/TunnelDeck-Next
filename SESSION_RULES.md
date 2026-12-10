# SESSION_RULES — TunnelDeck 持久规则（每次会话/上下文压缩后必读）

> 本文件是跨会话的持久记忆。上下文被压缩或接续时，先读本文件 + PRD，再动手。

## 硬约束

1. 功能唯一来源：原项目 `TunnelDeck/docs/PRD.md` + `TunnelDeck/docs/FUNCTION_INVENTORY.md`。119 项功能点；22 条「待确认」不编造，取默认值并列假设清单。
2. 形态：Windows 桌面 Flutter（tunnel_deck_app，本仓库 `TunnelDeck-app`），含托盘、单实例、cloudflared 进程管理、安装卸载。
3. UI 唯一体系 ForUI：先加载 `flutter-forui-spec` 技能；禁 Material/Cupertino 可视化组件；语义 token；Lucide；自绘标题栏；UI/字体缩放独立；系统托盘属 OS 能力可用插件。
4. 禁读：`TunnelDeck` 原项目源码；其他兄弟工程（如 cinevault）源码与组件。ForUI 只查技能 references 与 pub cache 包 API。
5. 系统集成（cloudflared 进程、托盘、自启动、注册表、安装卸载）全部可注入抽象 + mock；开发/测试期禁止真实弹出登录授权、禁改注册表、禁真实创建计划任务。
6. 架构：分层；状态管理统一；数据语义按 PRD 第 5 节；统一错误处理；关键逻辑可测。
7. 设计系统：完整 Token；明暗主题跟随+手动；UI 缩放 80–150%、字体 80–200%、内容密度独立。
8. 无头开发：只用 `flutter analyze`、`flutter test`、后台 `flutter build windows`；禁启动 exe/弹窗/截图/鼠标模拟。
9. 测试：每模块后跑测试；交付前 analyze 无错 + 全量测试 + Release 构建；测试报告含命令/总数/通过/失败/跳过及原因；禁删测试/skip/虚报。
10. 节奏：先盘点磁盘现状（上次完成设计令牌、数据/存储层、TunnelManager、l10n），补缺口后逐模块推进。

## 汇报协议

阶段里程碑主动汇报；阻塞提问；最终汇报：完成度（119 项对照）、测试报告、假设清单、剩余风险。再遇 429 直接报告"上游限流未恢复"并停下。

## 架构约定（本工程实现决策）

- 状态管理：`ChangeNotifier` + `InheritedNotifier`（`AppScope`），不引入第三方状态库。
- 分层：
  - `lib/core/models` 数据模型
  - `lib/core/storage` 路径、设置/元数据存储、应用日志
  - `lib/core/process` 进程网关抽象（`ProcessGateway`）+ 系统实现（`SystemProcessGateway`）
  - `lib/core/runtime` cloudflared 路径解析/版本/下载/登录
  - `lib/core/tunnel` TunnelManager
  - `lib/core/system` 单实例、自启动、安装卸载、托盘、窗口（全部接口 + 系统实现 + mock）
  - `lib/design` 设计令牌（AppTokens ThemeExtension）
  - `lib/features/*` 页面与对话框
  - `lib/l10n` ARB + 生成的本地化
- 所有系统副作用经接口注入，测试用 fake/mock；测试环境禁止真实注册表/登录/计划任务。
- 假设清单（22 条待确认取默认值）见 `ASSUMPTIONS.md`。
