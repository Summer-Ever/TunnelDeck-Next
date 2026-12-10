# TunnelDeck 测试与交付报告

> 环境说明：工程位于中文路径下的 `TunnelDeck-app` 目录。Release 构建经 `subst Z: "<工作区>"` 映射为 `Z:\TunnelDeck-app` 完成（CMake 在非 ASCII 路径下会失败）；构建后已用 `subst Z: /D` 删除本次自建映射，未触碰其他会话占用的盘符。

- 报告生成日期：2026-12-11
- 依据：原项目 `TunnelDeck/docs/PRD.md`、`FUNCTION_INVENTORY.md`
- 硬约束遵循：ForUI 唯一 UI 体系、系统集成全 mock、无头开发（只用 analyze / test / build）

---

## 1. 执行命令原文

```bash
# 静态检查（lib + test）
flutter analyze

# 全量测试（串行，不并发）
flutter test --concurrency=1

# 单个测试文件复跑（用于核对分文件统计）
flutter test test/tunnel_manager_test.dart
flutter test test/pages_test.dart
flutter test test/runtime_test.dart
flutter test test/storage_test.dart
flutter test test/models_test.dart
flutter test test/settings_test.dart
flutter test test/installer_test.dart
flutter test test/appearance_test.dart
flutter test test/tokens_test.dart
flutter test test/tray_coordinator_test.dart
flutter test test/system_services_test.dart
flutter test test/single_instance_test.dart

# Release 构建（经 Z: 映射规避中文路径）
cd /z/TunnelDeck-app
flutter build windows --release
```

关键输出：

```
Analyzing TunnelDeck-app...
No issues found! (ran in 3.4s)
```

```
00:26 +89: All tests passed!        # flutter test --concurrency=1
```

```
Building Windows application...    339.6s
√ Built build\windows\x64\runner\Release\tunnel_deck_app.exe
```

---

## 2. 测试结果总表

| 指标 | 数值 |
|---|---|
| 测试用例总数 | **89** |
| 通过 | **89** |
| 失败 | **0** |
| 跳过 | **0**（无 skip、无隐藏/删除的用例） |
| 执行方式 | `flutter test --concurrency=1`（串行） |
| 静态检查 | `flutter analyze` → No issues found! |

### 2.1 分文件统计

| 测试文件 | 用例数 | 覆盖内容 |
|---|---|---|
| `test/tunnel_manager_test.dart` | 29 | 初始化/加载/启停/日志轮转/创建回滚/编辑/删除/自启/日志读取/登录/云端连接轮询 |
| `test/pages_test.dart` | 8 | 隧道页空态、列表、缺 cloudflared 横幅、legacy 无删除、创建校验；设置页分区、开关持久化、运行时态 |
| `test/runtime_test.dart` | 7 | 路径解析 4 级优先级、版本缓存/失效、异常版本输出 |
| `test/storage_test.dart` | 7 | 设置/元数据读写往返与损坏回退、日志格式化与轮转 |
| `test/models_test.dart` | 6 | YAML 解析/渲染/往返、额外字段、ConfigException、路由相等性 |
| `test/settings_test.dart` | 6 | AppSettings 默认值/JSON/裁剪/copyWith、ManagedMeta |
| `test/installer_test.dart` | 6 | 安装复制过滤/8 条注册表值/快捷方式；卸载停隧道/删项/清数据/自删脚本；未安装拒绝 |
| `test/appearance_test.dart` | 4 | 三维缩放裁剪+持久化、通知、syncFrom 局部同步 |
| `test/tokens_test.dart` | 5 | 布局 token 线性缩放、密度仅作用垂直节奏、图标/侧栏 clamp、copyWith/lerp |
| `test/tray_coordinator_test.dart` | 5 | 提示/菜单构建、状态变化重建、启停/退出/自启分发、空列表占位 |
| `test/system_services_test.dart` | 4 | 开机自启查询/写入/改写（reg 走 mock） |
| `test/single_instance_test.dart` | 2 | 主实例信号副实例、端口被占用时副实例不挂起 |
| **合计** | **89** | 失败 0 / 跳过 0 |

---

## 3. 交付过程中修复的真实缺陷

### 缺陷 1（产品代码）：卸载「清理数据」失效

- 位置：`lib/core/system/windows_installer_service.dart`
- 现象：卸载流程在删除数据目录之后仍调用 `logger.info(...)`；`AppLogger` 写入 `%APPDATA%\TunnelDeck\app.log` 时会 `create(recursive: true)` 父目录，导致刚被 purge 的 dataDir 被重新创建，`installer_test` 的「卸载清数据」用例失败（`Directory(dataDir).existsSync()` 期望 false 实得 true）。
- 修复：将 purge 数据块移到日志写入之后（最后一步），避免后续任何日志写入重建目录。
- 验证：`test/installer_test.dart` 6/6 通过。

### 缺陷 2（测试代码）：widget 测试在 fake-async 区 await 真实文件 I/O 导致挂起

- 位置：`test/pages_test.dart`
- 现象：`testWidgets` 运行在 FakeAsync 区，`Harness.create`/`loadTunnels`/`saveMeta` 等真实 `dart:io` Future 在该区内永不完成，`flutter test` 表现为“did not complete”挂起（曾误判为单实例用例导致）。
- 修复：真实文件 I/O 与依赖它的回调改在 `tester.runAsync(...)` 中执行；同时把 legacy 行断言从“文本按钮”改为按 Lucide 图标断言（`FLucideIcons.pencil` 存在 / `trash2` 不存在），修正 `installer_test` 中 `List.contains` 误按元素全等的断言为子串匹配。
- 验证：`test/pages_test.dart` 8/8 通过，全量 89/89 通过。

> 说明：以上为已定位并修复的真实缺陷，均已由对应测试用例覆盖，无删除测试、无 skip、无虚报。

---

## 4. Release 构建

| 项目 | 内容 |
|---|---|
| 命令 | `cd /z/TunnelDeck-app && flutter build windows --release`（`Z:` 为工作区的 subst 映射） |
| 耗时 | **339.6s** |
| 结果 | `√ Built build\windows\x64\runner\Release\tunnel_deck_app.exe` |
| 产物路径 | `build\windows\x64\runner\Release\tunnel_deck_app.exe`（01:12） |
| 环境清理 | 已执行 `subst Z: /D` 删除本次映射；未触碰其他会话占用的盘符 |

---

## 5. 119 项完成度对照（完整版）

> 状态说明：全部 119 项均已实现并接入；「待确认」22 条的行为细节按 `docs/ASSUMPTIONS.md` 登记为默认取值。

### A. 应用外壳与窗口（12）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| A1 | 命令行参数解析（`--minimized` / `--uninstall`） | `lib/main.dart`（args 解析） | ✅ |
| A2 | 启动流程编排 | `lib/main.dart`（ensureDirs→settings→单实例→窗口→manager→runApp） | ✅ |
| A3 | 窗口初始化（尺寸/最小尺寸/隐藏标题栏/阻止默认关闭） | `lib/core/system/native_window_service.dart` | ✅ |
| A4 | `--minimized` 静默启动 | `lib/main.dart`（startHidden） | ✅ |
| A5 | 页面切换（隧道/设置） | `lib/app/shell/app_shell.dart`（IndexedStack） | ✅ |
| A6 | 运行中数量徽标 | `lib/app/shell/app_shell.dart`（runningCount 徽标） | ✅ |
| A7 | cloudflared 运行时状态块 + 跳转设置 | `lib/app/shell/app_shell.dart`（_RuntimeStatus） | ✅ |
| A8 | 窗口按钮（最小化/最大化/还原/关闭） | `lib/app/shell/app_shell.dart`（_CaptionButton） | ✅ |
| A9 | 关闭窗口行为（托盘或退出） | `lib/app/shell/app_shell.dart`（_handleClose） | ✅ |
| A10 | 卸载启动流程 | `lib/app/shell/app_shell.dart`（_runUninstallFlow） | ✅ |
| A11 | 显示/聚焦窗口 | `lib/core/system/native_window_service.dart`（showAndFocus） | ✅ |
| A12 | 退出流程 | `lib/app/shell/app_shell.dart`（stopAll→destroy→exit） | ✅ |

### B. 隧道页（14）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| B1 | 统计摘要（总数/运行/路由数） | `lib/app/pages/tunnels_page.dart`（_StatsRow）+ manager getters | ✅ |
| B2 | 刷新（cloudflared + 隧道列表） | `tunnels_page.dart`（_refresh → refreshAll） | ✅ |
| B3 | 新建隧道入口 | `tunnels_page.dart`（showTunnelEditorDialog） | ✅ |
| B4 | cloudflared 缺失横幅 + 前往设置 | `tunnels_page.dart`（_Banner danger） | ✅ |
| B5 | 外部 cloudflared 进程横幅 | `tunnels_page.dart`（externalCount 横幅） | ✅ |
| B6 | 空状态 | `tunnels_page.dart`（_EmptyState） | ✅ |
| B7 | 隧道行展示（状态/名称/标签/UUID或PID+时长/路由/自启/操作/错误） | `lib/app/pages/tunnel_row.dart` | ✅ |
| B8 | 运行时长格式化 | `tunnel_row.dart`（_formatUptime 分级） | ✅ |
| B9 | 启动/停止按钮 + busy 防重 | `tunnels_page.dart`（_busy 集合） | ✅ |
| B10 | 单隧道自启开关 | `tunnel_row.dart`（_AutoStartToggle → setAutoStart） | ✅ |
| B11 | 日志入口 | `tunnel_row.dart`（showLogsDialog） | ✅ |
| B12 | 信息入口 | `tunnel_row.dart`（showInfoDialog） | ✅ |
| B13 | 编辑入口 | `tunnel_row.dart`（showTunnelEditorDialog(tunnel)） | ✅ |
| B14 | 删除入口（仅托管） | `tunnel_row.dart`（managed 才显示 trash2） | ✅ |

### C. 设置页（13）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| C1 | 主题三选一（浅/深/系统） | `lib/app/pages/settings_page.dart` + `appearance_controller.dart` | ✅ |
| C2 | 关闭到托盘开关 | `settings_page.dart`（closeToTray） | ✅ |
| C3 | 开机自启开关（读/写注册表） | `settings_page.dart` + `windows_autostart_service.dart` | ✅ |
| C4 | 启动时自动运行隧道开关 | `settings_page.dart`（startTunnelsOnLaunch） | ✅ |
| C5 | cloudflared 状态展示（路径/版本/来源/登录态） | `settings_page.dart`（_RuntimeSection） | ✅ |
| C6 | 下载/更新 cloudflared（进度） | `settings_page.dart`（_download）+ `cloudflared_downloader.dart` | ✅ |
| C7 | 登录 Cloudflare | `settings_page.dart`（_login）+ `cloudflared_runtime.dart` | ✅ |
| C8 | 指定 cloudflared 路径 | `settings_page.dart`（_specifyPath） | ✅ |
| C9 | 重新检测 | `settings_page.dart`（_redetect → refreshCloudflared） | ✅ |
| C10 | 安装到本机 | `settings_page.dart`（_install）+ `windows_installer_service.dart` | ✅ |
| C11 | 打开数据/配置/日志目录 | `settings_page.dart`（_openDir）+ `windows_shell_service.dart` | ✅ |
| C12 | 卸载入口 | `settings_page.dart`（_uninstall → showUninstallDialog） | ✅ |
| C13 | 关于信息 | `settings_page.dart`（_AboutSection） | ✅ |

### D. 对话框与浮层（12）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| D1 | 通用确认对话框 | `lib/app/dialogs/dialog_layout.dart` / `simple_dialogs.dart` | ✅ |
| D2 | 删除隧道对话框（本地/云端复选） | `simple_dialogs.dart`（showDeleteTunnelDialog） | ✅ |
| D3 | 卸载对话框（清数据复选） | `simple_dialogs.dart`（showUninstallDialog） | ✅ |
| D4 | cloudflared 路径对话框 | `simple_dialogs.dart` | ✅ |
| D5 | 新建隧道表单 | `lib/app/dialogs/tunnel_editor_dialog.dart` | ✅ |
| D6 | 编辑隧道表单（仅路由） | `tunnel_editor_dialog.dart`（isEdit 分支） | ✅ |
| D7 | 表单前端校验（空行忽略/半填报错/至少1条） | `tunnel_editor_dialog.dart`（submit） | ✅ |
| D8 | 日志对话框（2s 刷新/暂停/清空/空态/倒序） | `lib/app/dialogs/logs_info_dialogs.dart`（Timer.periodic 2s） | ✅ |
| D9 | 信息对话框 | `logs_info_dialogs.dart`（infoOf 键值列表） | ✅ |
| D10 | 复制隧道信息到剪贴板 | `logs_info_dialogs.dart` + `feedback.dart`（copyToClipboard） | ✅ |
| D11 | 退出确认 | `simple_dialogs.dart`（showQuitDialog） | ✅ |
| D12 | 应用内轻提示（toast） | `lib/app/ui/feedback.dart`（showToast 错误6s/成功3s） | ✅ |

### E. 系统托盘（8）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| E1 | 托盘初始化（图标/提示/监听/菜单） | `lib/core/system/native_tray_service.dart`（initialize） | ✅ |
| E2 | 运行计数提示 | `lib/app/shell/tray_coordinator.dart`（_tooltip） | ✅ |
| E3 | 菜单重建（面板/隧道启停/自启/退出） | `tray_coordinator.dart`（_menu + 防重入/待重建） | ✅ |
| E4 | 托盘启停隧道（失败回显） | `tray_coordinator.dart`（toggle:<id>） | ✅ |
| E5 | 托盘开机自启切换 | `tray_coordinator.dart`（autostart 分发） | ✅ |
| E6 | 托盘退出 | `tray_coordinator.dart`（quit 分发） | ✅ |
| E7 | 左键显示窗口 / 右键弹菜单 | `native_tray_service.dart`（onShowWindow / 菜单） | ✅ |
| E8 | 菜单项点击分发 | `native_tray_service.dart`（MenuItemClickedEvent → onMenuSelected） | ✅ |

### F. 隧道管理核心（23）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| F1 | 幂等初始化 | `lib/core/tunnel/tunnel_manager.dart`（initialize/_initializing） | ✅ |
| F2 | 初始化序列（运行时/隧道/证书/轮询/自启） | `tunnel_manager.dart`（initialize） | ✅ |
| F3 | 加载隧道（元数据+目录扫描+默认配置+保留运行态） | `tunnel_manager.dart`（loadTunnels） | ✅ |
| F4 | 托管隧道构建（解析 YAML，失败记 lastError） | `tunnel_manager.dart`（_buildInfo/parse） | ✅ |
| F5 | 默认配置构建（unmanaged） | `tunnel_manager.dart`（loadTunnels legacy 分支） | ✅ |
| F6 | 启动隧道（进程/日志/错误监听） | `tunnel_manager.dart`（start/_pipe） | ✅ |
| F7 | 日志轮转（>4MB → .1，失败删除） | `tunnel_manager.dart`（start 中轮转） | ✅ |
| F8 | 停止隧道（taskkill /T /F + kill 兜底） | `tunnel_manager.dart`（stop → killTree） | ✅ |
| F9 | 切换启停 | `tunnel_manager.dart`（toggle） | ✅ |
| F10 | 输出管道与错误提取 | `tunnel_manager.dart`（_pipe：Registered 清错+致命关键字） | ✅ |
| F11 | 进程退出处理 | `tunnel_manager.dart`（onExit：非0设错） | ✅ |
| F12 | 配置校验（ingress validate） | `tunnel_manager.dart`（validate） | ✅ |
| F13 | 新建隧道（校验+创建+DNS+回滚） | `tunnel_manager.dart`（create） | ✅ |
| F14 | 编辑隧道（校验/备份/临时文件替换/失败恢复运行） | `tunnel_manager.dart`（update） | ✅ |
| F15 | 删除隧道（可选云端+本地+元数据+自启设置） | `tunnel_manager.dart`（delete） | ✅ |
| F16 | 单隧道自启持久化（元数据+settings 双写） | `tunnel_manager.dart`（setAutoStart） | ✅ |
| F17 | 读取日志（最近 N 行，默认 500） | `tunnel_manager.dart`（readLog） | ✅ |
| F18 | 清空日志 | `tunnel_manager.dart`（clearLog） | ✅ |
| F19 | 隧道信息汇总（9 字段） | `tunnel_manager.dart`（infoOf） | ✅ |
| F20 | 轮询调度（3s 基础，2/4/10 倍频） | `tunnel_manager.dart`（_poll） | ✅ |
| F21 | 外部进程计数 | `tunnel_manager.dart`（_refreshExternalCount） | ✅ |
| F22 | 云端连接数解析 | `tunnel_manager.dart`（_refreshRemoteConnections） | ✅ |
| F23 | 释放资源 | `tunnel_manager.dart`（dispose） | ✅ |

### G. cloudflared 运行时管理（8）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| G1 | 路径解析（4 级优先级） | `lib/core/runtime/cloudflared_runtime.dart`（resolve） | ✅ |
| G2 | 来源标签 | `cloudflared_runtime.dart`（sourceLabel） | ✅ |
| G3 | 版本检测（正则+路径缓存） | `cloudflared_runtime.dart`（version） | ✅ |
| G4 | 运行时巡检 | `cloudflared_runtime.dart`（inspect） | ✅ |
| G5 | 下载最新 Windows 版本 | `lib/core/runtime/cloudflared_downloader.dart` | ✅ |
| G6 | 登录 Cloudflare | `cloudflared_runtime.dart`（login） | ✅ |
| G7 | 运行时刷新（manager） | `tunnel_manager.dart`（refreshCloudflared） | ✅ |
| G8 | 设置自定义/下载路径 | `tunnel_manager.dart`（updateSettings + refresh） | ✅ |

### H. 安装与卸载（6）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| H1 | 安装（复制/快捷方式/注册表/自启改写） | `lib/core/system/windows_installer_service.dart`（install） | ✅ |
| H2 | 目录复制过滤（跳过 pdb/exp/lib/ilk 与 tunnels） | `windows_installer_service.dart`（_copyTree） | ✅ |
| H3 | 开始菜单快捷方式（PowerShell） | `windows_installer_service.dart`（_createShortcut） | ✅ |
| H4 | 卸载注册表项（8 个值） | `windows_installer_service.dart`（_writeUninstallKey） | ✅ |
| H5 | 卸载（停隧道/删快捷方式/删注册表/关自启/可选清数据/自删除） | `windows_installer_service.dart`（uninstall） | ✅ |
| H6 | 延迟自删除批处理 | `windows_installer_service.dart`（uninstallScript 生成） | ✅ |

### I. 系统集成（9）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| I1 | 开机自启查询 | `lib/core/system/windows_autostart_service.dart`（isEnabled） | ✅ |
| I2 | 开机自启设置/关闭 | `windows_autostart_service.dart`（enable/disable，`--minimized`） | ✅ |
| I3 | 安装后改写自启路径 | `windows_autostart_service.dart`（rewriteIfEnabled） | ✅ |
| I4 | 单实例获取（回环端口 47821） | `lib/core/system/tcp_single_instance_service.dart`（acquire） | ✅ |
| I5 | 唤醒主实例 | `tcp_single_instance_service.dart`（_signalShow） | ✅ |
| I6 | 释放单实例 | `tcp_single_instance_service.dart`（release） | ✅ |
| I7 | 通用 CLI 执行器（超时/退出码/输出合并） | `lib/core/process/system_process_gateway.dart`（run） | ✅ |
| I8 | 枚举 cloudflared PID | `system_process_gateway.dart`（listCloudflaredPids） | ✅ |
| I9 | 结束进程树 | `system_process_gateway.dart`（killTree） | ✅ |

### J. 配置存储与日志（11）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| J1 | 目录准备 | `lib/core/storage/paths.dart`（ensureDirectories） | ✅ |
| J2 | 路径常量（数据/云目录/安装/注册表快捷方式等） | `paths.dart`（getters） | ✅ |
| J3 | 设置加载/保存 | `lib/core/storage/settings_store.dart`（load/saveSettings） | ✅ |
| J4 | 元数据加载/保存 | `settings_store.dart`（load/saveMeta） | ✅ |
| J5 | 设置模型与默认值 | `lib/core/models/app_settings.dart`（AppSettings） | ✅ |
| J6 | 元数据模型 | `app_settings.dart`（ManagedMeta） | ✅ |
| J7 | 隧道/路由运行时模型 | `lib/core/models/tunnel_route.dart` + `app_settings.dart`（TunnelInfo） | ✅ |
| J8 | YAML 读取（路由/catch-all/额外字段） | `lib/core/models/tunnel_config.dart`（parse） | ✅ |
| J9 | YAML 写入（TunnelDeck 格式 + 标量转义） | `tunnel_config.dart`（render） | ✅ |
| J10 | 应用日志（1MB 轮转，格式固定） | `lib/core/storage/app_logger.dart` | ✅ |
| J11 | 配置往返测试 | `test/models_test.dart`（write→read 保留额外字段） | ✅ |

### K. 构建与平台（3）

| # | 功能点 | 实现落点 | 状态 |
|---|---|---|---|
| K1 | 依赖声明（window_manager/tray_manager/http/yaml 等） | `pubspec.yaml` | ✅ |
| K2 | 资源（图标 ico/png、双族系字体） | `pubspec.yaml` + `assets/` | ✅ |
| K3 | Windows runner（单窗口等模板能力） | `windows/runner/` | ✅ |

**合计：A12 + B14 + C13 + D12 + E8 + F23 + G8 + H6 + I9 + J11 + K3 = 119/119 已实现。**

---

## 6. 假设清单

22 条「待确认」事项的默认取值与实现决策见 `docs/ASSUMPTIONS.md`（Q1–Q22 与 FUNCTION_INVENTORY 编号一一对应）。

---

## 7. 剩余风险

- 实机验证缺口：Snap Layouts、托盘左/右键与菜单、无边框拖拽、真实 cloudflared 登录/下载、卸载自删除句柄释放（Q19/Q21 等）依赖真实 Windows 行为，测试用 mock 覆盖逻辑但非系统级验证。
- 真实 `cloudflared tunnel login` 需人工浏览器授权，开发/测试期按约束未触发。
- 下载二进制仅校验字节数、不验签（Q16），生产环境如需供应链加固应追加签名校验。
