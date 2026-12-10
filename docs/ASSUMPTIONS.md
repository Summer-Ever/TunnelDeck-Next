# ASSUMPTIONS — 22 条「待确认」的默认取值与实现决策

> 依据：`TunnelDeck/docs/PRD.md` 第 10 章、`FUNCTION_INVENTORY.md` 第 2 章（Q1–Q22）。
> 规则：不编造需求；无法从文档确定的行为取「最接近原实现语义 + 用户风险最小」的默认值，并在此登记。
> 编号与 FUNCTION_INVENTORY 的 Q 编号一一对应。

| # | 事项 | 采用的默认值 / 实现决策 | 依据与影响 |
|---|---|---|---|
| Q1 | `cloudflared tunnel login` 交互与超时 | 直接以 5 分钟超时执行 `cloudflared tunnel login`，以「退出码 0 且 `cert.pem` 存在」判定成功；不解析 URL、不内嵌浏览器。失败提示「登录未完成，请重试」 | 与原实现一致；浏览器由 cloudflared 自行唤起。无浏览器环境视为失败 |
| Q2 | 凭据文件位置假设 | 创建隧道时把 `credentials-file` 固定写为 `~/.cloudflared/<uuid>.json`（`AppPaths.credentialsFile`） | 依赖 cloudflared 默认行为；若版本改变默认位置需实测修正 |
| Q3 | 删除隧道不清理凭据文件 | 本地删除仅移除 `tunnels/<id>.yml`、`logs/<id>.log` 与元数据；保留 `~/.cloudflared/<uuid>.json` | 保守：凭据可能被手工配置复用；「同时删除云端隧道」为可选项 |
| Q4 | 编辑丢弃路由 `path` / 额外字段 | 编辑器只采集 hostname + service；保存后路由级 `path`、`httpHostHeader` 等丢失。顶层标量与 catch-all 保留 | 按 PRD「验收按当前实现判定」；如需保留可在后续版本扩展编辑器 |
| Q5 | 编辑默认配置重写注释/顺序 | 写回 `~/.cloudflared/config.yml` 会丢失注释与键顺序；保留顶层标量、路由与 catch-all 服务 | 与原实现一致；渲染器固定输出格式 |
| Q6 | 单实例端口 47821 被非本应用占用 | 连接成功发送 `show` 后本进程退出；连接失败/其他异常则记录日志并继续作为主实例运行 | 极端场景表现为「启动即退出」，已在日志中可诊断 |
| Q7 | 第二实例携带 `--uninstall` | 第二实例只唤醒已有实例并退出，不执行卸载 | 卸载通常由注册表 `UninstallString` 直接调用，无并发实例 |
| Q8 | 创建回滚无条件删云端隧道 | 校验/写入失败时删除本地配置并执行 `cloudflared tunnel delete -f <uuid>`，不询问；已创建的 DNS 记录保留 | 与原实现一致；回滚目标是最小化残留隧道 |
| Q9 | 外部同 uuid 进程 | 不接管、不区分来源；外部 `cloudflared.exe` 仅计数展示（排除本应用自有 PID） | 运行状态以本应用子进程为准 |
| Q10 | 无文件系统监听 | 不监听文件变更；外部修改配置需点击「刷新」或重启 | 与原实现一致，避免轮询成本 |
| Q11 | 隧道排序 | 顺序固定为「元数据顺序 → 自动导入的 yml → 默认配置」，不按名称/状态排序 | 与原实现一致 |
| Q12 | 编辑/刷新后连接数闪烁 | `remoteConnections` 以 id 为键缓存在 manager 内，重载后沿用旧值，直到下一次 12 秒轮询覆盖 | 优于原实现的短暂归零，避免闪烁 |
| Q13 | 重载后 `startedAt` | 重载隧道时从旧对象复制 `startedAt`/`pid`（进程仍在运行时），运行时长不重置 | 修正原实现缺陷；重载不再使「已运行」变短 |
| Q14 | `Paths.webviewDir` 未使用 | 不声明、不使用该目录 | 遗留项，无影响 |
| Q15 | 托盘快速连续启停 | 托盘操作走 `TunnelManager.toggle`；`start` 有 `_busy` 防重入，`stop` 幂等；托盘菜单重建有防重入与待重建队列 | 并发启停被串行化，不会产生重复进程 |
| Q16 | 下载不校验签名/哈希 | 仅从 GitHub 发布资产下载 `cloudflared-windows-amd64.exe`；用 GitHub API 的 `size` 做完整性字节校验，不校验签名 | 与原实现一致；如需供应链加固应后续加签名校验 |
| Q17 | 服务地址校验宽松 | 仅要求以 `http` 开头（`httpfoo` 亦通过），与界面提示的 `http://`/`https://` 不完全一致 | 与原实现一致，避免误伤特殊服务串 |
| Q18 | 未登录时连接数恒 0 | 连接数轮询需登录；未登录时静默失败显示 0。设置页展示「登录状态」以提示原因 | 与原实现一致；不额外弹窗 |
| Q19 | 卸载自删除依赖文件句柄 | 生成 `%TEMP%\tunneldeck_uninstall_<stamp>.bat`：等待 2 秒 → `rmdir /s /q` → 自删；批处理忽略删除错误 | 与原实现一致；若句柄未释放会残留目录 |
| Q20 | 精简 Windows 上 tasklist/PowerShell/注册表 | 假定为标准 Windows：`tasklist /FO CSV`、PowerShell WScript.Shell、`reg.exe` 可用；失败仅记日志不崩溃 | 与原实现一致 |
| Q21 | 无边框窗口 Snap Layouts | 使用 `window_manager` 0.7.x 原生 API + 自绘标题栏，最大化按钮包 `MaximizeButtonArea` 以保留 Snap Layouts | 功能属系统窗口行为，需实机验证 |
| Q22 | 自启隧道失败仅记日志 | 启动时自动启动失败只写 `app.log`，不弹窗、不打断界面 | 与原实现一致；避免开机即弹错 |

## 其他实现级决策（非待确认项）

- 本地化：默认 `zh`，同时提供 `en`；ForUI 组件文案由 `FLocalizations` 提供，应用文案走 ARB。
- 主题：仅 light/dark 两套静态缓存 `FThemeData`（桌面形态），保证相等性、避免切换闪烁。
- 字体：body = Inter（ForUI 内置）+ Noto Sans SC fallback；display = Source Serif 4 + Noto Serif SC。
- 缩放：UI 缩放仅作用于布局 token；字体缩放仅走 `MediaQuery.textScaler`（与系统字号叠加后 clamp [0.8, 2.0]）；内容密度仅作用于垂直节奏。
- 系统集成全部经接口（`AutostartService`/`InstallerService`/`SingleInstanceService`/`ShellService`/`TrayService`/`WindowService`/`ProcessGateway`）注入，测试使用 fake，绝不触碰真实注册表/进程/登录。
- Inno Setup 安装包（`windows/installer/tunneldeck.iss`）：用户级安装（`PrivilegesRequired=lowest`），默认目录 `{localappdata}\Programs\TunnelDeck`；只写开始菜单快捷方式、可选桌面快捷方式与 HKCU 卸载注册项，不改系统/无需管理员。卸载仅删除 `{app}\data`（随包运行时数据），**保留** `%APPDATA%\TunnelDeck`（`settings.json`、`tunnels\*.yml`、`logs\*.log`）与 `~/.cloudflared` 凭据/证书，用户隧道配置与日志跨卸载不丢失；需彻底清除时由用户在设置页手动「清理数据」或删除该目录。
