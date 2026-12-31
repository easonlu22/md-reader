# Markdown Reader EXT 3.6.34 解锁版 · 安装与使用说明

> 本仓库交付物：`unlocked-extension/`、`md-reader-3.6.34-unlocked.zip`、本说明；旧包 `md-reader-3.6.33-unlocked.zip` 保留为历史归档。仓库原有 2.x 源码未做任何改动。
>
> 交付日期：2026-12-30（初版）　最近升版：2026-12-31　目标版本：3.6.34（Manifest V3）　扩展 ID（保留原 `key`）：`medapdbncneneejhbgcjceippjlfkmkg`
>
> 最近更新：2026-12-31 · 升版 3.6.34（`manifest.json` 的 `version`/`version_name` 与 3 个 bundle 版本常量 `3.6.33`→`3.6.34`，4 文件 5 处等长替换，解锁逻辑不变；见 §9）；保留切换文档时地址栏/链接同步（见 §3.2 第 5 条与 §9）与 2026-12-30 Esc 快捷键修复。ZIP 已重建并同步校验值。

---

## 1. 交付物

| 交付物 | 路径（相对仓库根目录） | 说明 |
|---|---|---|
| 解包目录 | `unlocked-extension\` | 最终版：35 个文件（3.6.34），可直接用 Chrome「加载已解压的扩展程序」加载；不含 `_metadata\` |
| ZIP 包 | `md-reader-3.6.34-unlocked.zip` | 与解包目录**逐字节同内容**（35 条目、0 差异），压缩包**根目录直接是 `manifest.json`**；12,190,149 字节，SHA-256 `a8b9b18b7c2b8a21bf8cc14618b5938b0133d7214bd307b68ed8267ce7c0a3b7`（含 2026-12-30 Esc 快捷键修复、2026-12-31 地址栏链接同步与 3.6.34 升版，见 §9） |
| 本说明 | `UNLOCKED-README.md` | 安装、解锁清单、使用、回滚、差异与风险 |

最终解包目录共 35 个文件、合计 17,821,497 字节，ZIP 与解包目录逐条目 SHA-256 一致（0 失配）。完整逆向分析与打包证据未入库。

> 历史归档：旧包 `md-reader-3.6.33-unlocked.zip`（3.6.33 解锁版，12,190,149 字节，SHA-256 `3e23b9b740bf99ad04650303b7d9ac2aff514bb9a709feb194127aca89bc1528`）保留不动，仅作历史归档；当前交付以 `md-reader-3.6.34-unlocked.zip` 为准。

> ZIP 不能直接通过“加载已解压”安装：请先解压得到一个含 `manifest.json` 的目录，再按下文步骤加载（不要解压成多一层嵌套目录）。

---

## 2. 安装步骤（Chrome / Edge 等 Chromium 内核浏览器）

1. 打开浏览器，地址栏输入 `chrome://extensions`（Edge 为 `edge://extensions`）并回车。
2. 打开右上角（或左侧）的 **「开发者模式 / Developer mode」** 开关。
3. 点击 **「加载已解压的扩展程序 / Load unpacked」**。
4. 在目录选择框中选中本仓库根目录下的 `unlocked-extension` 目录（或你解压 ZIP 后得到的、直接包含 `manifest.json` 的那一层目录），确认。
5. 列表中出现 **Markdown Reader**（版本 3.6.34）即加载成功；建议点击扩展栏拼图图标把它固定到工具栏。
6. **本地 Markdown 文件必做**：在 `chrome://extensions` 找到 Markdown Reader → 点击「详情 / Details」→ 打开 **「允许访问文件网址 / Allow access to file URLs」**。否则 `file:///...` 本地文件与本地文件夹目录不会触发扩展。
7. 若浏览器里已装有商店原版（同 ID `medapdbncneneejhbgcjceippjlfkmkg`），请先停用/移除原版，再加载解锁版，避免同一扩展 ID 冲突。建议在独立浏览器 Profile 中测试，避免影响日常配置。

### 安装后的自检

- 打开任意本地 `.md` 文件（或 `https://` 上的 `.md` 链接），应正常渲染。
- 点击工具栏图标打开弹窗 → **Plugins** 页：TOC / Katex / Mermaid / TaskLists 的选项不再置灰，MultimdTable 的 multiline / headerless / multibody / autolabel 可用。
- 打开一个本地文件夹 URL（如 `file:///路径/到/目录/`，以 `/` 结尾，且 `enableFolderUrl` 偏好保持默认开启）：侧栏应显示文件夹树、搜索、排序、Keep Folders Top、Show Hidden Files 等 Pro 控件。
- 在文件夹列表中点击另一篇文档：地址栏应同步变为目标文档链接，标题/正文/左侧文件树与当前项高亮保持一致（整页加载）；Ctrl/Meta 点击仍在新标签打开目标；Back/Forward 页默认回 outline（一次性标记已消费，bfcache 除外），见 §3.2 第 5 条。
- 打开 **Options → Profile**：无账号/离线时也应显示 Pro 方案视图（不再落到 Guest Mode 引导）。
- 点击工具栏图标打开 popup：未登录时顶部账户卡应显示 `Pro` / `Account`（中文 `账户`），不再显示 `Guest mode` / `游客模式` 或 `Sign in` / `登录`。
- 在 TOC 插件选项中设置自定 `omitTag`（默认 `<!-- omit from toc -->`）后，带该注释的标题不应出现在目录中，但正文标题仍正常显示。

---

## 3. 解锁内容清单

### 3.1 最终修改总览（5 个 JS bundle；解锁 16 处 / 9 hunk + Esc 快捷键 1 处 / 1 hunk + 地址栏链接同步 3 处 / 2 hunk，共 20 处 / 12 hunk；另 3.6.34 升版做版本字面量等长替换 5 处：`manifest.json` 2 处 + 3 个 bundle 各 1 处，不计入逻辑 hunk）

| 文件（相对扩展根） | 修改点 | 效果 |
|---|---|---|
| `dist/background/index.mjs` | 2 处（角色解析 `Oc()`、`isPro` 计算） | 后台角色恒为 `pro` / `active` / `subscribed:true`，`isPro` 恒真 |
| `dist/content/index.global.js` | 8 处（角色解析 `$se()`、`isPro` 计算、本地目录 URL 闸门、TOC `omitTag` 消费、Esc 退出放大态、地址栏链接同步 A/B/C 3 处） | 内容脚本角色恒为 Pro；`isPro` 恒真；本地文件夹 URL 闸门去掉 Pro 角色判断（仍尊重用户 `enableFolderUrl` 偏好）；TOC `omitTag` 子选项生效（见 §3.2）；Mermaid 等语法图展开后 Esc 退出并恢复滚动（见 §3.2 第 4 条、§9）；点击文件树叶子时真实导航并恢复文件夹侧栏/当前项高亮（见 §3.2 第 5 条、§9） |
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
4. **Esc 快捷键修复（`dist/content/index.global.js` 的 `xNt` 放大逻辑内 1 处，line 1098）**
   - 原 `keydown` 监听绑在图表外层 `div.mdr-mermaid-block` 上，鼠标点击全屏按钮后焦点落到 `document.body`，按 Esc 时事件路径不经过该 `div`，导致无法退出放大。现改为在展开时把 `document` 级 `keydown` 处理器 `L` 注册到当前文档：仅当 Esc 且当前实例处于 `mdr-mermaid-expanded` 状态时，`preventDefault()` / `stopPropagation()` 并收起，同时按原逻辑恢复展开前保存的 `html/body` 内联 `overflow`（解除滚动锁）；收起或实例脱离 DOM 时注销监听。
    - 图片查看器（`mdr-gallery`，含 PlantUML 生成的 `<img>`）放大后按 Esc 关闭的能力原版已有（`window` 级 `["Esc","Escape"]` 监听），本次未改动、不新增重复监听。改动位置、行为与边界详见 §9。
5. **切换文档时地址栏/链接同步（`dist/content/index.global.js`，A/B/C 共 3 处，line 335、1098×2）**
   - 原实现点击文件树叶子时只调用 `bne(D.href)` / `DKe(D.href)` / `changeRaw` 在正文内替换，地址栏、`location`、标题与 history 均停留在旧文档；`file://` 下对另一文件 URL 调用 `history.replaceState/pushState` 会因 `location.origin === "null"` 抛 `SecurityError`，无法只改地址栏不加载新页。
   - **A（叶子分支，line 335）**：普通左键点击改为写入一次性 `sessionStorage["mdr-doc-switch"] = D.href`（`try/catch` 保护）后执行 `location.href = D.href` 真实整页导航；不使用 `location.replace`，保留浏览器 Back/Forward 历史。Ctrl/Meta 点击仍走原生新标签，不写标记、不改变当前 tab。
   - **C（启动消费，line 1098）**：content 启动时读取并立即 `removeItem` 标记；仅当 `new URL(marker).href === location.href` 时将 `Wt.currentSideType` 设为 `"folder"`，否则保持默认 `"outline"`；存储或 URL 解析异常被 `try/catch` 吞掉，不中断启动。
   - **B（挂载恢复，line 1098）**：App `onMounted` 非目录分支在原有 `baseFileURL/fileURL` 赋值后，仅当 `Wt.isLocal && Wt.currentSideType === "folder" && !Wt.sideFolder.tree.length && i.value` 时，以当前文档所在目录 URL 调用既有 `renderFolder(dirUrl)` 拉取文件树；树节点高亮继续用 `fileURL` 与节点 `href` 比较。复用原 `renderFolder` / `bg-fetch` 链路，不改 background、不新增权限。
   - **边界**：每次切换为整页重载（自然回到顶部，原 `beforeunload` 滚动记忆保留）；Back/Forward 页因标记已一次性消费，默认回 outline（若浏览器命中 bfcache 则保留原 DOM 状态）；新标签/新窗口直开、中键/右键新标签默认 outline；目录索引页不变；错配/陈旧标记会被消费但不切 folder；`sessionStorage` 不可用时仍可导航但新页回 outline；目标不存在沿用浏览器原生错误页。详见 §9。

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

- `manifest.json` 仅将 `version` / `version_name` 由 `3.6.33` 升为 `3.6.34`（2 处等长替换）；`key` 保留以维持扩展 ID 不变，`update_url` 保留（但对解压扩展不生效），权限等其余字段未改。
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
| 仓库原版 2.x 源码 | **零改动**。本次解锁交付只在仓库根新增 `unlocked-extension/`、`md-reader-3.6.34-unlocked.zip`、`UNLOCKED-README.md`；旧包 `md-reader-3.6.33-unlocked.zip` 保留为历史归档；`LATEST-RELEASE.md`、`release-channels.json`、`tools/` 为渠道资料，与解锁补丁无关 |
| `ext-3.6.33-orig` → 最终 `unlocked-extension/`（3.6.34） | 8 个路径不同：5 个 JS bundle 有解锁逻辑改动（12 个 hunk、20 处字符串级修改：解锁 9 hunk / 16 处 + Esc 快捷键 1 hunk / 1 处 + 地址同步 2 hunk / 3 处），其中 3 个 bundle 另有 1 处 `3.6.33`→`3.6.34` 版本常量等长替换；`manifest.json` 仅 `version` / `version_name` 2 处改为 `3.6.34`（升版替换，不计入逻辑 hunk）；`_metadata/computed_hashes.json`（206,924 B）与 `_metadata/verified_contents.json`（5,788 B）在 unlocked 中不存在（orig 仍保留，合计 212,712 B）。其余 29 个文件逐字节一致。orig 37 文件、unlocked 35 文件；orig 快照未在最终交付中修改。逻辑解锁补丁计数仍为 20 处 / 12 hunk，版本字面量替换 5 处单列 |
| 上一版交付（`md-reader-3.6.33-unlocked.zip` 及当时 `unlocked-extension/` 快照）→ 当前 `unlocked-extension/`（3.6.34） | 35 个文件中 31 个逐字节一致；仅 4 个文件因 3.6.34 升版变化（各改 1~2 个版本字符、文件字节数均不变）：`manifest.json`、`dist/assets/__uno-Bic5pZ1t.js`、`dist/background/index.mjs`、`dist/content/index.global.js`（SHA-256 见 §9）；上一版 3.6.33 包与当时 `unlocked-extension` 快照为 35/35 一致；交付目录不含 `_metadata/`，旧包保留为历史归档 |
| 上游 3.6.33 原包 | 5 个 JS bundle 共 20 处最小字符串修改（12 hunk，其中 Esc 快捷键 1 处 / 1 hunk、地址栏链接同步 3 处 / 2 hunk；见 §3.1–3.2、§9）；另为 3.6.34 升版做 5 处版本字面量等长替换（`manifest.json` 的 `version`/`version_name` 2 处 + 3 个 bundle 各 1 处，不计入逻辑 hunk）；交付不包含 `_metadata/`；`manifest.json` 除版本字段外未改。完整逆向分析证据与 patch 文件未入库 |
| 完整性元数据 | 原树 `verified_contents.json` 的 35 个 `root_hash` 中已有 13 个与当时 3.6.33 基线文件不符（8 个 locale、logo、NotoSerifSC.woff、content index/style、manifest），`computed_hashes.json` 25/25 匹配当时 3.6.33 基线文件——即基线本身已不是商店签名原件；3.6.34 升版后 manifest 与 3 个 bundle 哈希亦随之变化。Chrome「加载已解压」不校验 `_metadata`，故删除后不影响加载，也避免被误当作“原版未改”的证据 |

> 说明：首次打包时 `ext-3.6.33-unlocked` 曾为 37 文件（含 `_metadata`）；最终交付前实测已为 35 文件（不含 `_metadata`，目录 mtime 10:13:39，早于后续对 bundle 的修改）。因此最终统一 diff 将这两个 `_metadata` 文件记为删除，应用到上游 orig 副本后可重建出与 unlocked 完全一致的 35 文件；Esc 快捷键补丁为在此基础上对 `dist/content/index.global.js` 的 1 处追加（见 §9）；地址栏链接同步为再对同一文件的 3 处追加（2 hunk，见 §9）；3.6.34 升版仅对 `manifest.json` 与 3 个 bundle 做版本字面量等长替换，不改变上述历史说明。最终以本仓库交付目录与 ZIP 的校验结果为准（见 §1、§6）。

---

## 6. 最终交付验证记录

- 解包目录：35 个文件 / 17,821,497 字节；`_metadata/` 不存在；与重建后的 ZIP 解压结果逐文件逐字节比对 35/35 一致（0 缺失 / 0 多余 / 0 失配，见 §9）。
- `manifest.json`：JSON 解析通过（Manifest V3、version 3.6.34、version_name 3.6.34、`key` 392 字符、`update_url` 保留）；`default_popup`、`background.service_worker`、`options_ui.page`、全部 `content_scripts.js/css`、icons/action icons、`web_accessible_resources(assets/*)` 引用文件全部存在（0 缺失）。
- 语法检查：5 个修改后的 bundle 全部通过（4 个 `.js` 用 `node --check`，`dist/background/index.mjs` 以 `node --input-type=module --check` 方式检查），exit 0（3.6.34 升版后已复核 5 个 bundle 全部 exit 0）。
- 解锁补丁基线核对（3.6.33 期历史，Esc 快捷键补丁前）：完整 diff（LF 行尾，CR=0；7 文件 / 11 hunk）在上游 orig 临时副本上 `git -c core.autocrlf=false apply --check` 与 `apply` 均 exit 0，重建后 35 文件与最终 unlocked 逐文件 SHA-256 0 失配；完整 patch 文件与逆向分析证据未入库。
- Esc 快捷键补丁核对（3.6.33 期历史，2026-12-30）：仅替换 `dist/content/index.global.js:1098` 的 1 个字符串块（0-based UTF-16 offset `3138939..3139427` → `3138939..3139620`，488 → 681 字符，净增 193 字符/字节）；`node --check` exit 0；`git apply --check --reverse patch.diff` 通过；除该块外与补丁前文件完全相同。独立端到端复验（隔离 Chrome for Testing 159 加载最终 unlocked-extension）：172/172 断言通过；图片查看器 Esc/Close、Mermaid flowchart/sequence/gantt 展开后 Esc 退出并恢复滚动、未放大态 Esc 无副作用。
- 地址栏链接同步补丁核对（3.6.33 基线，2026-12-31）：在 Esc 版基础上仅再替换 `dist/content/index.global.js` 的 3 个字符串块（A line 335：95→86 字符；B line 1098：122→288 字符；C line 1098：95→270 字符），净增 332 字符/字节；`patch.diff` 为 1 文件 / 2 hunk（B、C 同在 line 1098）；`node --check` exit 0；除这 3 块外与 Esc 版逐字节相同；SHA-256 `78ca5e814f77d44d8e5d1d47755eb8ada5f54a5b1ec25760322a0efc0db76123` → `47a71ab3175bda8bbb17774ff8dc65b67cc18f048e807b195f640985f2f8e95c`（3.6.34 升版后为 `e8089d0738f96b7c75a7587a1c6a414b34fd1f8d031fd48e913cb951fe8d99c9`，见 §9）。t:29 在隔离 Chrome 副本完成真实点击切换冒烟 32/32 通过；最终交付阶段 t:31 又在全新隔离 Chrome 中加载 ZIP 解包副本，完成地址栏同步 127/127 断言与 Esc 回归（控制台 0 error / 0 warning，见 §9）。
- ZIP（3.6.34）：35 条目（35 唯一、0 空条目），无 `_metadata`、无反斜杠路径，`manifest.json` 仅在根目录；条目顺序、时间戳与全部 Deflate 压缩方式沿用旧 ZIP（`md-reader-3.6.33-unlocked.zip`）；与解包目录条目集完全一致（setdiff=0），逐条目解压 SHA-256 与磁盘一致（0 失配），用 `Expand-Archive` 解压到临时目录后 35 文件逐字节一致（0 缺失 / 0 多余 / 0 失配）；相对旧 ZIP 解包结果 31 个文件逐字节一致，仅 4 个版本相关文件变化（`manifest.json` 3,656→3,656 字节；`dist/assets/__uno-Bic5pZ1t.js` 450,884→450,884；`dist/background/index.mjs` 255,176→255,176；`dist/content/index.global.js` 5,852,126→5,852,126；对应 ZIP 条目压缩后大小 1,253 / 159,607 / 88,260 / 1,698,667 字节均不变；SHA-256 见 §9）。ZIP 大小 12,190,149 字节，SHA-256 `a8b9b18b7c2b8a21bf8cc14618b5938b0133d7214bd307b68ed8267ce7c0a3b7`；旧包 `md-reader-3.6.33-unlocked.zip` 保留为历史归档（12,190,149 字节，SHA-256 `3e23b9b740bf99ad04650303b7d9ac2aff514bb9a709feb194127aca89bc1528`）。
- 前序修复验证：popup P1–P4 反向替换后与 orig 逐字符相等；`R7()` 在 Node mock 下游客 0 次网络调用、已登录调用 `/auth/v1/logout` 1 次；TOC omitTag 的 9 项 Node 单测全部 PASS。
- **未做项（如实说明）**：3.6.33 基线已在隔离 Chrome 中加载 ZIP 解包副本完成地址栏同步/Esc 端到端验收（t:31 127/127 断言）及独立 Esc 全量验收（t:26 172/172 断言）；3.6.34 升版仅做版本字面量等长替换，已通过 JSON 解析、5 个 bundle 语法检查、逐字符 diff 与 ZIP 35/35 校验，未再重跑隔离 Chrome 端到端；未对 Pro 门控、账号登录、云同步等全部功能做穷举回归（前序为 Node 单测/仿真与静态核对）。首次安装请按 §2 自检；若某功能不生效，请先确认「允许访问文件网址」与 `enableFolderUrl` 设置，并查看扩展的 Service Worker 错误。

---

## 7. 风险提示

- **合规 / 授权风险**：解锁 Pro 权益会绕过开发者的付费门控，可能违反其许可协议/服务条款。请仅用于个人学习、研究与备份等合法用途，不要商用、公开分发或传播；若长期使用请支持作者购买正版 Pro。
- **非官方构建**：本包来自第三方解包与修改，并非 Chrome 应用商店签名原件；原树 `_metadata` 本就与内容不一致（逆向分析实测）。请只从可信来源加载，不要使用来路不明的同名包；可用 §1 的 ZIP SHA-256 核对完整性（完整逆向分析证据与逐文件哈希清单未入库）。
- **无自动更新**：解压扩展不经过商店更新，`update_url` 不生效；上游发布新版本后本包不会自动跟进，浏览器/扩展 API 变更可能导致失效。
- **开发者模式提示**：加载解压扩展需长期开启开发者模式，Chrome 启动时可能弹出“停用开发者模式扩展”提示，且开发者模式扩展可能带来更高安全暴露面。
- **数据与隐私**：补丁不新增网络请求，但扩展原有代码仍保留 `https://mdreaderapi.bener.cc/*` 的 host 权限与登录/账号相关逻辑，登录账号或联网时仍可能按原逻辑访问网络；请勿用未经审计的第三方扩展处理敏感文档。修改后的 `options` 在有真实登录邮箱时仍会调用原 `fetchUserDate`。
- **功能/稳定性风险**：修改为压缩后 bundle 的字符串级替换，已在 Node 下通过语法检查，并在隔离 Chrome 中完成 Esc 与地址栏同步的针对性端到端回归（基于 3.6.33 基线；3.6.34 仅做版本字面量等长替换，未重跑端到端），但未做全功能穷举回归；个别交互（订阅/账号状态显示、插件选项持久化、目录权限）可能与商店原版表现不同。遇到异常时按 §4 回滚到官方版即可。
- **同 ID 覆盖**：保留 `key` 使扩展 ID 与官方版相同，便于复用配置，但也会与商店版互斥；两者不能同时启用。若担心配置被同步/影响日常使用，请使用独立 Profile。
- **已知功能边界（未改变）**：本包仅解除客户端 Pro 门控；账户资料、订阅记录、支付、云同步等依赖服务端的功能仍以服务端返回为准，不伪造响应、不写入假账户数据。TOC `omitTag` 是修复上游暴露但未实现的子选项（空/未配置时 no-op），其余上游既有行为与限制未改动：本地文件夹 URL 仍受用户 `enableFolderUrl` 偏好控制（默认开启）；有真实登录 email 时 Options Profile 仍会请求 `fetchUserDate`（离线时保留原有错误 toast）；定价/营销数据原样保留；popup 账户卡仅做展示层修改。

---

## 8. 参考

- 仓库内相关文件：
  - `unlocked-extension/` — 35 个文件的最终解包目录（3.6.34，不含 `_metadata/`）
  - `md-reader-3.6.34-unlocked.zip` — 当前交付 ZIP（SHA-256 见 §1）；旧包 `md-reader-3.6.33-unlocked.zip` 保留为历史归档
  - `LATEST-RELEASE.md`、`release-channels.json`、`tools/fetch-latest-md-reader.ps1` — 发布渠道实测记录与一键获取脚本
- 完整逆向分析证据未入库，包括打包核对、验证与回归报告、逐文件哈希清单以及补丁文件。

---

## 9. 变更记录

### 2026-12-31 · 升版 3.6.34（ZIP 重建）

- **背景**：本地当前解锁版由 3.6.33 升为 3.6.34，交付包重命名为 `md-reader-3.6.34-unlocked.zip`；旧包 `md-reader-3.6.33-unlocked.zip` 保留为历史归档。
- **改动文件**：4 个文件、共 5 处版本字面量等长替换（`3.6.33` → `3.6.34`，字符数不变），不改任何解锁逻辑、不新增权限：
  - `manifest.json`：2 处（`version`、`version_name`），3,656 字节不变，SHA-256 `1f9348dc7226f81f1ad2f3ada64447785302f838e14ca75d3ad1668c412a15fe` → `505a823c775ab6dec78a0bf962747a6c054927906c3257af41c3f4cf9656deda`。
  - `dist/assets/__uno-Bic5pZ1t.js`：1 处（line 33 `const zm` 版本常量），450,884 字节不变，SHA-256 `e64e4eb1781bb072147910ea40984cd428d6cc2be140b2b5fb6a9500b6505af1` → `25f6bb6350f24c1f05c94c3581cbf55dad23a5f477e90bcc7ceaf048bcf89f07`。
  - `dist/background/index.mjs`：1 处（line 29 `const Is` 版本常量），255,176 字节不变，SHA-256 `7d8efee786ec0dd0f9b03c3425168633d0df47d45d54eb2185c4dde078524668` → `5d42b00b168510b550eceb5c1f49d6c8afc03663bd79fcb9be4e8064d0a567c8`。
  - `dist/content/index.global.js`：1 处（line 36 `const Bse` 版本常量），5,852,126 字节不变，SHA-256 `47a71ab3175bda8bbb17774ff8dc65b67cc18f048e807b195f640985f2f8e95c` → `e8089d0738f96b7c75a7587a1c6a414b34fd1f8d031fd48e913cb951fe8d99c9`。
  - 其余 31 个文件与上一版 `unlocked-extension/` 逐字节一致；`options`、`popup` 两个 bundle 不含版本常量，未改动；全目录无 `3.6.33` 残留。解锁逻辑补丁计数仍为 20 处 / 12 hunk，上述版本字面量替换不计入逻辑 hunk。
- **验证**：`manifest.json` JSON 解析通过（`version` / `version_name` 均为 `3.6.34`）；5 个已修改 bundle 语法检查 exit 0（4 个 `.js` 用 `node --check`，`background/index.mjs` 用 `node --input-type=module --check`）；逐字符比对确认每个文件仅版本字面量差异；解包目录 35/35 SHA-256 与新 ZIP 一致（0 失配）；相对旧 ZIP（`md-reader-3.6.33-unlocked.zip`）解包结果仅上述 4 个文件变化、31 个逐字节一致。本次升版未重跑隔离 Chrome 端到端（3.6.33 期的 127/127、172/172 断言见下）。
- **交付物更新**：
  - ZIP：`md-reader-3.6.34-unlocked.zip` 新建，12,190,149 字节，SHA-256 `a8b9b18b7c2b8a21bf8cc14618b5938b0133d7214bd307b68ed8267ce7c0a3b7`；35 条目，根目录直接 `manifest.json`，条目顺序、时间戳与全部 Deflate 压缩方式沿用旧 ZIP；旧包 `md-reader-3.6.33-unlocked.zip`（12,190,149 字节，SHA-256 `3e23b9b740bf99ad04650303b7d9ac2aff514bb9a709feb194127aca89bc1528`）保留为历史归档。
  - `UNLOCKED-README.md`：同步当前版本/当前包名、ZIP 大小与 SHA-256、总字节、差异计数说明、校验记录与本节。
  - `LATEST-RELEASE.md`、`tools/fetch-latest-md-reader.ps1`：同步当前本地交付基线与 `BaselineVersion` 默认值（3.6.34）；渠道历史观测数据（2026-12-30 快照）与 `release-channels.json` 保持不变。
  - 仓库 `.gitignore`：新增 `!md-reader-3.6.34-unlocked.zip`，保留 `!md-reader-3.6.33-unlocked.zip`。

### 2026-12-31 · 切换文档时地址栏/链接同步（ZIP 重建）

- **背景**：点击文件树叶子原先只替换正文，地址栏/`location`/标题与 history 仍停留在旧文档；`file://` 下对另一文件 URL 调 `history.replaceState/pushState` 会因 `location.origin === "null"` 抛 `SecurityError`，因此改为真实整页导航，并用 `sessionStorage` 一次性标记恢复文件夹状态。
- **改动文件**：仅 `dist/content/index.global.js` 的 3 处 / 2 hunk（A line 335：95→86 字符；C/B 同在 line 1098：122→288 字符、95→270 字符），净增 332 字符/字节。其余 34 个文件逐字节未变。文件大小 5,851,794 → 5,852,126 字节；SHA-256 `78ca5e814f77d44d8e5d1d47755eb8ada5f54a5b1ec25760322a0efc0db76123` → `47a71ab3175bda8bbb17774ff8dc65b67cc18f048e807b195f640985f2f8e95c`。
- **行为**：
  - **A（line 335，叶子点击）**：普通左键先把 `D.href` 写入 `sessionStorage["mdr-doc-switch"]`（`try/catch`），再执行 `location.href = D.href` 真实整页导航；不用 `location.replace`，保留 Back/Forward 历史。Ctrl/Meta 点击仍走原生新标签，不写标记、不改变当前 tab。
  - **C（line 1098，启动消费）**：读取标记后立即 `removeItem`；仅当 `new URL(marker).href === location.href` 时把 `Wt.currentSideType` 设为 `"folder"`，否则保持默认 `"outline"`；存储/URL 异常被吞掉，不中断启动。
  - **B（line 1098，挂载恢复）**：App `onMounted` 非目录分支保持 `baseFileURL/fileURL` 原有赋值后，仅当 `Wt.isLocal && Wt.currentSideType === "folder" && !Wt.sideFolder.tree.length && i.value` 时，按当前文档目录 URL 调既有 `renderFolder(dirUrl)` 恢复文件树；当前项高亮继续按 `fileURL` 与节点 `href` 比较。复用原 `renderFolder` / `bg-fetch` 链路，不改 background、不新增权限。
- **边界**：
  - 每次切换为整页重载，自然回到顶部；原 `beforeunload` 滚动记忆保留。
  - Back/Forward 页因一次性标记已消费，默认回 outline；若浏览器命中 bfcache 则保留原 DOM 状态。新窗口/新标签直开、中键/右键新标签默认 outline；目录索引页不变。
  - 错配/陈旧标记会被消费但不切 folder；`sessionStorage` 不可用时仍导航但新页回 outline；目标不存在沿用浏览器原生错误页。
- **验证**：`node --check` exit 0；`patch.diff` 仅 1 文件 / 2 hunk（B、C 同 line 1098），补丁前后除 3 块外逐字节相同。t:29 用隔离 Chrome 副本执行真实点击冒烟 `00 → 14 → 02 → 15`：32/32 检查通过，控制台 0 error / 0 warning。最终交付阶段 t:31 以全新隔离 Chrome 加载 ZIP 解包副本复验：127/127 断言通过、console error/exception=0，5 次真实点击切换（00/14/02/15/14→00）及刷新、Back/Forward、Ctrl+点击与 Esc 回归全部通过，ZIP 35/35 逐文件 SHA-256 一致。
- **交付物更新**：
  - ZIP：`md-reader-3.6.33-unlocked.zip` 重建，12,190,006 → 12,190,149 字节；SHA-256 `9fb2880e0cd7de1b7c833a0a68181e9471ce76e9bebdb3a17f73911ff1395e74` → `3e23b9b740bf99ad04650303b7d9ac2aff514bb9a709feb194127aca89bc1528`；35 条目，根目录直接 `manifest.json`，条目顺序与 Deflate 压缩方式沿用旧 ZIP；解包到临时目录与 `unlocked-extension/` 35/35 文件逐字节一致（0 缺失 / 0 多余 / 0 失配）；相对上一版 ZIP 解包结果 34 个文件逐字节一致，仅 `dist/content/index.global.js` 变化。
  - `UNLOCKED-README.md`：同步 ZIP 大小与 SHA-256、总字节、差异计数（20 处 / 12 hunk）、地址栏链接同步行为与边界、校验记录（本节）。

### 2026-12-30 · Esc 快捷键修复（ZIP 重建）

- **背景**：Mermaid 等语法图（`div.mdr-mermaid-block`）放大/全屏后，原 Esc 监听绑在图表外层 `div` 上；鼠标点击全屏按钮后焦点落到 `document.body`，Esc 事件路径 `body → html → document → window` 不经过该 `div`，原监听收不到，导致无法用 Esc 退出放大。
- **改动文件**：仅 `dist/content/index.global.js`（line 1098，0-based UTF-16 offset `3138939..3139427` → `3138939..3139620`，488 → 681 字符，净增 193 字符/字节）。其余 34 个文件逐字节未变。文件大小 5,851,601 → 5,851,794 字节；SHA-256 `12a4be5ae16fb9c693759a77bdc77e247abe4ffe5741793daaddd96dcacda09d` → `78ca5e814f77d44d8e5d1d47755eb8ada5f54a5b1ec25760322a0efc0db76123`。
- **行为**：
  - **Mermaid 等语法图**：展开后按 Esc，由展开时注册到当前文档的 `document` 级 `keydown` 处理器 `L` 捕获；仅当当前实例处于 `mdr-mermaid-expanded` 状态时执行 `preventDefault()` / `stopPropagation()` 并收起，按原逻辑恢复展开前保存的 `html/body` 内联 `overflow`（解除滚动锁），同步恢复全屏按钮状态并重新排版；收起时注销监听。全屏按钮再次点击收起、缩放/旋转/平移等原有行为不变。
  - **图片查看器（`mdr-gallery`，含 PlantUML）**：Markdown 原始 `<img>`、原始 HTML `<img>` 与 PlantUML fence 生成的 `<img>` 点击放大后，按 Esc 关闭。该能力原版已有（`window` 级 `["Esc","Escape"]` 监听），本次未修改 `mdr-gallery` 代码，也不新增重复全局监听。
  - **其他**：Graphviz 在本 bundle 中无独立放大实现；KaTeX 为静态 HTML，无放大/关闭逻辑，均不在本次范围。
- **边界**：
  - Esc 仅在放大态生效；未展开实例不注册监听。
  - 监听随展开注册、随收起注销；若展开中的实例被重渲染/从 DOM 移除，下一次 Esc 检测到 `!r.isConnected` 时自行注销，不误关其他图表。该路径下旧状态可能残留的 `overflow` 锁属既有重渲染限制，本最小补丁不引入额外机制。
  - 多个 Mermaid 同时展开时，各实例的 `document` 监听会在同一次 Esc 各自收起；共享 `overflow` 保存/恢复模型沿用原实现，未改动。
- **验证**：`node --check` exit 0；补丁前后除该 193 字节块外完全相同；`git apply --check --reverse patch.diff` 通过；独立端到端复验 172/172 断言通过（t:26，隔离 Chrome 加载最终 unlocked-extension）；最终 ZIP 解包副本在 t:31 回归中 Esc 亦全部通过。
- **交付物更新**：
  - ZIP：`md-reader-3.6.33-unlocked.zip` 重建，12,189,952 → 12,190,006 字节；SHA-256 `8b525f46787e6fbdfb9954174968a70c3ad4d99491eb1e011ecdda0fac8e6015` → `9fb2880e0cd7de1b7c833a0a68181e9471ce76e9bebdb3a17f73911ff1395e74`；35 条目，根目录直接 `manifest.json`，条目顺序与 Deflate 压缩方式沿用旧 ZIP；解包到临时目录与 `unlocked-extension/` 35/35 文件逐字节一致（0 缺失 / 0 多余 / 0 失配）。
  - `UNLOCKED-README.md`：同步 ZIP 大小与 SHA-256、改动清单、Esc 行为与边界（本节）。
