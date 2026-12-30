# Markdown Reader EXT 3.6.33 解锁版 · 安装与使用说明

> 本仓库新增三件交付物：`unlocked-extension/`、`md-reader-3.6.33-unlocked.zip`、本说明。仓库原有 2.x 源码未做任何改动。
>
> 交付日期：2026-12-30　目标版本：3.6.33（Manifest V3）　扩展 ID（保留原 `key`）：`medapdbncneneejhbgcjceippjlfkmkg`

---

## 1. 交付物

| 交付物 | 路径（相对仓库根目录） | 说明 |
|---|---|---|
| 解包目录 | `unlocked-extension\` | 最终版：35 个文件，可直接用 Chrome「加载已解压的扩展程序」加载；不含 `_metadata\` |
| ZIP 包 | `md-reader-3.6.33-unlocked.zip` | 与解包目录**逐字节同内容**（35 条目、0 差异），压缩包**根目录直接是 `manifest.json`**；12,189,952 字节，SHA-256 `8b525f46787e6fbdfb9954174968a70c3ad4d99491eb1e011ecdda0fac8e6015` |
| 本说明 | `UNLOCKED-README.md` | 安装、解锁清单、使用、回滚、差异与风险 |

最终解包目录共 35 个文件、合计 17,820,972 字节，ZIP 与解包目录逐条目 SHA-256 一致（0 失配）。完整逆向分析与打包证据未入库。

> ZIP 不能直接通过“加载已解压”安装：请先解压得到一个含 `manifest.json` 的目录，再按下文步骤加载（不要解压成多一层嵌套目录）。

---

## 2. 安装步骤（Chrome / Edge 等 Chromium 内核浏览器）

1. 打开浏览器，地址栏输入 `chrome://extensions`（Edge 为 `edge://extensions`）并回车。
2. 打开右上角（或左侧）的 **「开发者模式 / Developer mode」** 开关。
3. 点击 **「加载已解压的扩展程序 / Load unpacked」**。
4. 在目录选择框中选中本仓库根目录下的 `unlocked-extension` 目录（或你解压 ZIP 后得到的、直接包含 `manifest.json` 的那一层目录），确认。
5. 列表中出现 **Markdown Reader**（版本 3.6.33）即加载成功；建议点击扩展栏拼图图标把它固定到工具栏。
6. **本地 Markdown 文件必做**：在 `chrome://extensions` 找到 Markdown Reader → 点击「详情 / Details」→ 打开 **「允许访问文件网址 / Allow access to file URLs」**。否则 `file:///...` 本地文件与本地文件夹目录不会触发扩展。
7. 若浏览器里已装有商店原版（同 ID `medapdbncneneejhbgcjceippjlfkmkg`），请先停用/移除原版，再加载解锁版，避免同一扩展 ID 冲突。建议在独立浏览器 Profile 中测试，避免影响日常配置。

### 安装后的自检

- 打开任意本地 `.md` 文件（或 `https://` 上的 `.md` 链接），应正常渲染。
- 点击工具栏图标打开弹窗 → **Plugins** 页：TOC / Katex / Mermaid / TaskLists 的选项不再置灰，MultimdTable 的 multiline / headerless / multibody / autolabel 可用。
- 打开一个本地文件夹 URL（如 `file:///路径/到/目录/`，以 `/` 结尾，且 `enableFolderUrl` 偏好保持默认开启）：侧栏应显示文件夹树、搜索、排序、Keep Folders Top、Show Hidden Files 等 Pro 控件。
- 打开 **Options → Profile**：无账号/离线时也应显示 Pro 方案视图（不再落到 Guest Mode 引导）。
- 点击工具栏图标打开 popup：未登录时顶部账户卡应显示 `Pro` / `Account`（中文 `账户`），不再显示 `Guest mode` / `游客模式` 或 `Sign in` / `登录`。
- 在 TOC 插件选项中设置自定 `omitTag`（默认 `<!-- omit from toc -->`）后，带该注释的标题不应出现在目录中，但正文标题仍正常显示。

---

## 3. 解锁内容清单

### 3.1 最终修改总览（5 个 JS bundle、16 处字符串级修改、9 个 hunk）

| 文件（相对扩展根） | 修改点 | 效果 |
|---|---|---|
| `dist/background/index.mjs` | 2 处（角色解析 `Oc()`、`isPro` 计算） | 后台角色恒为 `pro` / `active` / `subscribed:true`，`isPro` 恒真 |
| `dist/content/index.global.js` | 4 处（角色解析 `$se()`、`isPro` 计算、本地目录 URL 闸门、TOC `omitTag` 消费） | 内容脚本角色恒为 Pro；`isPro` 恒真；本地文件夹 URL 闸门去掉 Pro 角色判断（仍尊重用户 `enableFolderUrl` 偏好）；TOC `omitTag` 子选项生效（见 §3.2） |
| `dist/assets/__uno-Bic5pZ1t.js` | 3 处（共享 UI 角色解析 `Wm()`、`isPro` 计算、`R7()` 游客登出守卫） | 弹窗 / 选项页等共享 UI 角色恒为 Pro，`isPro` 恒真；游客 Sign Out 仅清本地状态不发请求（见 §3.2） |
| `dist/assets/options-Ck4wAnDf.js` | 3 处（Options → Profile 展示层） | 无 email 也按已登录 Pro 布局展示；仅当存在真实 email 时才拉取用户信息；始终结束 loading 骨架屏；无账号时显示名兜底为 `Pro` |
| `dist/assets/popup-C7zMucjf.js` | 4 处（弹窗顶部账户卡展示层） | 未登录也显示 Pro 账户样式、名称 `Pro`、右侧 `Account`/`账户`；不再出现游客文案（见 §3.2） |

### 3.2 本次额外修复

1. **popup 未登录显示 Pro（`dist/assets/popup-C7zMucjf.js`，P1–P4 共 4 处）**
   - 未登录（本地无 email）时，顶部账户卡不再带 `not-login` 游客 class，名称显示字面量 `Pro`，右侧标签为 `Account`（中文 `账户`）；不再渲染 “Guest mode / 游客模式”、“Sign in / 登录” 以及 `guestFreeFeatures` 免费功能说明行。真实登录（email 非空）仍显示原 email，行为不变。
2. **TOC `omitTag` 子选项修复（`dist/content/index.global.js` 的 `A2t` 函数内 1 处）——属于上游子选项未实现的修复**
   - 上游 3.6.33 已在 TOC 插件默认配置、设置界面与 i18n 中暴露 `omitTag`（默认 `<!-- omit from toc -->`），但 TOC 收集函数 `A2t` 从未读取该选项，导致带该注释标记的标题仍进入目录（配置项存在但没有实现）。
   - 本次仅让 `A2t` 消费这个已有选项：当 `omitTag` 为非空字符串且标题原文或其行内子 token 包含该标记时，该标题不进入目录；正文标题本身仍照常渲染；`omitTag` 为空、未配置或非字符串时行为与旧版完全一致（no-op）。这是修复上游已暴露但未实现的子选项，不是新增功能，也不涉及付费门控。
3. **游客 Sign Out 不再发登出请求（`dist/assets/__uno-Bic5pZ1t.js` 的 `R7()`，1 处）**
   - 无 `accessToken` / `refreshToken` 的游客点击 Options → Profile 的 Sign Out 时，仅执行 `wa()` 清空本地账户状态并返回，不再调用 `POST /auth/v1/logout`；真实已登录用户（任一 token 存在）仍保持原 `wa()` + `POST /auth/v1/logout` 行为。

### 3.3 解锁后可用的 Pro 权益（代码实际门控）

1. **Markdown 插件选项（markdownPluginOptions）**
   - TOC、Katex、Mermaid、TaskLists：整组插件选项可改（不再置灰、不再回退默认值）。
   - MultimdTable：`multiline` / `headerless` / `multibody` / `autolabel` 解锁（`rowspan` 原本免费）。
   - Linkify / FrontMatter / Alert 原本即免费，无变化。
2. **文件夹目录（Folder Directory）**
   - 本地 `file://` 且以 `/` 结尾的目录 URL 可进入目录模式并渲染。
   - 侧栏文件夹搜索、目录树点击、排序菜单（名称/大小/修改时间 × 升降序）、Keep Folders Top、Show Hidden Files 可用；不再显示 Upgrade 引导卡。
3. **账户 / Profile 展示**
   - Profile 页展示 Pro 方案视图（Pro 徽标、Current Plan: Pro plan），离线/未登录也不弹鉴权错误、不触发 pricing 请求；有真实登录账号时仍保留原用户信息拉取逻辑。

### 3.4 未改动 / 不包含的内容

- **不修改** `manifest.json`（`key` 保留以维持扩展 ID 不变；`update_url` 保留，但对解压扩展不生效）。
- **不绕过服务端、不伪造服务端响应、不写入账号存储、不新增联网请求**。补丁只让本地权益判定恒为 Pro。
- 不包含任何新依赖或远程代码；原有 `host_permissions`（`https://mdreaderapi.bener.cc/*`）与 auth-bridge 内容脚本原样保留。
- 原版 2.x 源码目录（`src/`、`build/`、`package.json` 等）与本解锁版无关，未改动、不可用本包重建上游 2.x。

---

## 4. 使用与回滚

### 使用

- 与正常扩展一致：打开 `.md` / `.mdx` / `.mdc` / `.mkd` / `.markdown` / `.txt`（及目录 URL）即可阅读；点击工具栏图标可配置外观、插件、下载/账号等选项。
- 本地目录浏览：需先在扩展详情中开启「允许访问文件网址」，并保持选项中的 `enableFolderUrl` 开启；然后在地址栏打开 `file:///路径/到/目录/`（结尾带 `/`）。
- 插件选项：弹窗 → Plugins 页直接调整即可，Pro 选项现在会真正传入渲染器。

### 回滚

1. 打开 `chrome://extensions` → 找到解锁版 Markdown Reader → 点击 **「移除 / Remove」**（或仅关闭开关即可临时停用）。
2. 重新从 Chrome 应用商店安装官方版即可（官方版会以同一扩展 ID 重新安装）。
3. 说明：Chrome 卸载扩展会清除该扩展的本地存储（`chrome.storage.local` 中的偏好设置等），如需保留配置请先记录；卸载重装同 ID 官方扩展后，Chrome 同步可能会把云端旧设置恢复回来。
4. 若想完全不残留：使用新的浏览器 Profile，或删除本说明开头的三件交付物（`unlocked-extension\`、zip、本 README）；原版源码不受影响。
5. 如需重新加载解锁版：移除后再次「加载已解压」指向 `unlocked-extension` 目录即可，无需重新解压 ZIP。

---

## 5. 与原版 / 上游的差异

| 对比对象 | 差异 |
|---|---|
| 仓库原版 2.x 源码 | **零改动**。本次解锁交付只在仓库根新增 `unlocked-extension/`、`md-reader-3.6.33-unlocked.zip`、`UNLOCKED-README.md`；`LATEST-RELEASE.md`、`release-channels.json`、`tools/` 为渠道资料，与解锁补丁无关 |
| `ext-3.6.33-orig` → 最终 `ext-3.6.33-unlocked` | 7 个路径不同：5 个 JS bundle 有改动（9 个 hunk、16 处字符串级修改）；`_metadata/computed_hashes.json`（206,924 B）与 `_metadata/verified_contents.json`（5,788 B）在 unlocked 中不存在（orig 仍保留，合计 212,712 B）。其余 30 个文件逐字节一致。orig 37 文件、unlocked 35 文件；两份快照均未在最终交付中修改 |
| 最终 `ext-3.6.33-unlocked` → `unlocked-extension/` | 35/35 文件逐字节一致（SHA-256 0 失配）；交付目录不含 `_metadata/` |
| 上游 3.6.33 原包 | 5 个 JS bundle 共 16 处最小字符串修改（9 hunk，见 §3.1–3.2）；交付不包含 `_metadata/`；`manifest.json` 未改。完整逆向分析证据与 patch 文件未入库 |
| 完整性元数据 | 原树 `verified_contents.json` 的 35 个 `root_hash` 中已有 13 个与当前文件不符（8 个 locale、logo、NotoSerifSC.woff、content index/style、manifest），`computed_hashes.json` 25/25 匹配当前文件——即基线本身已不是商店签名原件。Chrome「加载已解压」不校验 `_metadata`，故删除后不影响加载，也避免被误当作“原版未改”的证据 |

> 说明：首次打包时 `ext-3.6.33-unlocked` 曾为 37 文件（含 `_metadata`）；最终交付前实测已为 35 文件（不含 `_metadata`，目录 mtime 10:13:39，早于后续对 bundle 的修改）。因此最终统一 diff 将这两个 `_metadata` 文件记为删除，应用到上游 orig 副本后可重建出与 unlocked 完全一致的 35 文件。最终以本仓库交付目录与 ZIP 的校验结果为准（见 §1、§6）。

---

## 6. 最终交付验证记录

- 解包目录：35 个文件 / 17,820,972 字节；`_metadata/` 不存在；与最终 `ext-3.6.33-unlocked` 逐文件 SHA-256 比对 35/35 一致（0 失配）。
- `manifest.json`：JSON 解析通过（Manifest V3、version 3.6.33、`key` 392 字符、`update_url` 保留）；`default_popup`、`background.service_worker`、`options_ui.page`、全部 `content_scripts.js/css`、icons/action icons、`web_accessible_resources(assets/*)` 引用文件全部存在（0 缺失）。
- 语法检查：5 个修改后的 bundle 全部通过（4 个 `.js` 用 `node --check`，`dist/background/index.mjs` 以 `node --input-type=module --check` 方式检查），exit 0。
- 补丁重建核对：完整 diff（LF 行尾，CR=0；7 文件 / 11 hunk）在上游 orig 临时副本上 `git -c core.autocrlf=false apply --check` 与 `apply` 均 exit 0，重建后 35 文件与最终 unlocked 逐文件 SHA-256 0 失配；完整 patch 文件与逆向分析证据未入库。
- ZIP：35 条目（35 唯一、0 空条目），无 `_metadata`、无反斜杠路径，`manifest.json` 仅在根目录；与解包目录条目集完全一致（setdiff=0），逐条目解压 SHA-256 与磁盘一致（0 失配），用 `Expand-Archive` 解压到临时目录后 35 文件逐字节一致。ZIP 大小 12,189,952 字节，SHA-256 `8b525f46787e6fbdfb9954174968a70c3ad4d99491eb1e011ecdda0fac8e6015`。
- 前序修复验证：popup P1–P4 反向替换后与 orig 逐字符相等；`R7()` 在 Node mock 下游客 0 次网络调用、已登录调用 `/auth/v1/logout` 1 次；TOC omitTag 的 9 项 Node 单测全部 PASS。
- **未做项（如实说明）**：最终交付阶段未启动真实 Chrome 对最终 zip/解压目录做「加载已解压 → popup / TOC / 文件夹 / Profile」端到端运行时实测；上述为静态完整性验证 + 前序的 Node 单测/仿真。首次安装请按 §2 自检；若某功能不生效，请先确认「允许访问文件网址」与 `enableFolderUrl` 设置，并查看扩展的 Service Worker 错误。

---

## 7. 风险提示

- **合规 / 授权风险**：解锁 Pro 权益会绕过开发者的付费门控，可能违反其许可协议/服务条款。请仅用于个人学习、研究与备份等合法用途，不要商用、公开分发或传播；若长期使用请支持作者购买正版 Pro。
- **非官方构建**：本包来自第三方解包与修改，并非 Chrome 应用商店签名原件；原树 `_metadata` 本就与内容不一致（逆向分析实测）。请只从可信来源加载，不要使用来路不明的同名包；可用 §1 的 ZIP SHA-256 核对完整性（完整逆向分析证据与逐文件哈希清单未入库）。
- **无自动更新**：解压扩展不经过商店更新，`update_url` 不生效；上游发布新版本后本包不会自动跟进，浏览器/扩展 API 变更可能导致失效。
- **开发者模式提示**：加载解压扩展需长期开启开发者模式，Chrome 启动时可能弹出“停用开发者模式扩展”提示，且开发者模式扩展可能带来更高安全暴露面。
- **数据与隐私**：补丁不新增网络请求，但扩展原有代码仍保留 `https://mdreaderapi.bener.cc/*` 的 host 权限与登录/账号相关逻辑，登录账号或联网时仍可能按原逻辑访问网络；请勿用未经审计的第三方扩展处理敏感文档。修改后的 `options` 在有真实登录邮箱时仍会调用原 `fetchUserDate`。
- **功能/稳定性风险**：修改为压缩后 bundle 的字符串级替换，已在 Node 下通过语法检查，但未在真实 Chrome 中做全功能回归；个别交互（订阅/账号状态显示、插件选项持久化、目录权限）可能与商店原版表现不同。遇到异常时按 §4 回滚到官方版即可。
- **同 ID 覆盖**：保留 `key` 使扩展 ID 与官方版相同，便于复用配置，但也会与商店版互斥；两者不能同时启用。若担心配置被同步/影响日常使用，请使用独立 Profile。
- **已知功能边界（未改变）**：本包仅解除客户端 Pro 门控；账户资料、订阅记录、支付、云同步等依赖服务端的功能仍以服务端返回为准，不伪造响应、不写入假账户数据。TOC `omitTag` 是修复上游暴露但未实现的子选项（空/未配置时 no-op），其余上游既有行为与限制未改动：本地文件夹 URL 仍受用户 `enableFolderUrl` 偏好控制（默认开启）；有真实登录 email 时 Options Profile 仍会请求 `fetchUserDate`（离线时保留原有错误 toast）；定价/营销数据原样保留；popup 账户卡仅做展示层修改。

---

## 8. 参考

- 仓库内相关文件：
  - `unlocked-extension/` — 35 个文件的最终解包目录（不含 `_metadata/`）
  - `md-reader-3.6.33-unlocked.zip` — 最终交付 ZIP（SHA-256 见 §1）
  - `LATEST-RELEASE.md`、`release-channels.json`、`tools/fetch-latest-md-reader.ps1` — 发布渠道实测记录与一键获取脚本
- 完整逆向分析证据未入库，包括打包核对、验证与回归报告、逐文件哈希清单以及补丁文件。
