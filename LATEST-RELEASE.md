# Markdown Reader 最新版本发布渠道与获取方式

> 实测时间：2026-12-30 09:55–10:00（Asia/Shanghai）
> 实测基线：Chrome 已安装 3.6.33；用于对比的同版本解包快照未入库
> 机器可读登记：[release-channels.json](release-channels.json)　一键获取脚本：[tools/fetch-latest-md-reader.ps1](tools/fetch-latest-md-reader.ps1)
>
> 当前本地交付基线：**3.6.34 解锁版**（见 [UNLOCKED-README.md](UNLOCKED-README.md)）；本页渠道实测数据为 2026-12-30 的历史快照（当时商店最新为 3.6.33），未随本地升版改写；一键获取脚本的 `-BaselineVersion` 默认值已同步为 3.6.34。

## 结论（TL;DR）

| 项 | 结果 |
|---|---|
| **推荐自动更新入口** | Chrome CRX 更新服务 `https://clients2.google.com/service/update2/crx` |
| Chrome 扩展 ID | `medapdbncneneejhbgcjceippjlfkmkg` |
| Chrome 渠道最新实测版本 | **3.6.33**（与已安装 3.6.33 相同，当前无需更新） |
| Chrome Web Store 页面 | 200，Version 3.6.33，Updated November 7, 2026（4.6 分） |
| CRX 实测 | 12,162,263 字节，SHA-256 `b9d6afb8580c53d49dc0c4bc185f4de2856ed6b2ad9328694c82529c467dd4d4`，CRX3（header 1310 字节），解包 manifest.version=**3.6.33** |
| Edge 渠道 | 最新 **3.6.24**（落后于 Chrome），扩展 ID `djnplooklihmkcioemdjfcednfkpiodc` |
| Firefox 渠道 | 最新 **2.17.1**（AMO，另一条版本线），slug `markdown-reader-ext` |
| GitHub / 官网 | GitHub Releases/Tags 最新仅 `v2.12.8`（2.x 线，无 3.x 资产）；官网仅跳转三大商店 |

**后续一键更新**：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\fetch-latest-md-reader.ps1
# 或
pwsh -NoProfile -File .\tools\fetch-latest-md-reader.ps1
```

> 以上命令在仓库根目录执行。脚本默认输出到系统临时目录下的 `md-reader-latest`（`Join-Path ([IO.Path]::GetTempPath()) 'md-reader-latest'`，即 `%TEMP%\md-reader-latest`），可用 `-OutputDirectory` 覆盖。

---

## 一、发布渠道总表

| 渠道 | 平台 | URL | 实测状态 | 最新版本 | 获取方式 / 备注 |
|---|---|---|---|---|---|
| Chrome Web Store 页面 | Chrome / Chromium / Arc | https://chromewebstore.google.com/detail/markdown-reader/medapdbncneneejhbgcjceippjlfkmkg | 200 | 3.6.33（Updated Nov 7, 2026） | 人工查看/安装；页面 HTML 内嵌 manifest 3.6.33 |
| **Chrome CRX 更新服务（推荐）** | Chrome / Chromium / Arc | `https://clients2.google.com/service/update2/crx` | 200（XML） | **3.6.33** | `response=updatecheck` 拿版本/大小/SHA-256；`response=redirect` 拿 CRX |
| Chrome CRX 重定向下载 | Chrome / Chromium / Arc | 见下方 §2.2 | 302 → 200 | 3.6.33 | 返回 `application/x-chrome-extension`，即 CRX3 |
| Edge Add-ons 页面 | Microsoft Edge | https://microsoftedge.microsoft.com/addons/detail/markdown-reader/djnplooklihmkcioemdjfcednfkpiodc | 200 | 3.6.24 | ID-only URL 也可 |
| Edge 详情 JSON API | Microsoft Edge | `https://microsoftedge.microsoft.com/addons/getproductdetailsbycrxid/djnplooklihmkcioemdjfcednfkpiodc` | 200 | 3.6.24 | `version` 字段；最后更新 2026-07-21T22:31:28+08:00 |
| Edge CRX 更新服务 | Microsoft Edge | `https://edge.microsoft.com/extensionwebstorebase/v1/crx` | 302 → 200 | 3.6.24 | 必须带 `installsource=ondemand`（见 §3） |
| Firefox AMO API | Firefox | `https://addons.mozilla.org/api/v5/addons/addon/markdown-reader-ext/` | 200 | 2.17.1（2026-07-24） | 返回 JSON + XPI URL；自动化首选 |
| Firefox AMO 页面 | Firefox | https://addons.mozilla.org/firefox/addon/markdown-reader-ext/ | 200（Cloudflare 挑战页） | — | 非浏览器 UA 只拿到 `Client Challenge`，人工用浏览器打开 |
| GitHub Releases / Tags | 源码 / 旧版 2.x | https://github.com/md-reader/md-reader/releases | 200 | `v2.12.8`（仅 2.x） | `Heroor/md-reader` 重定向至此；无 3.x release 资产；REST API 实测返回 403 rate limit |
| 官方主页 | landing | https://md-reader.github.io | 200 | — | 仅三商店 + GitHub 外链，无直接 3.x zip/crx 下载 |

> 上表所有 URL 均为实测地址；`release-channels.json` 中有每条渠道的扩展 ID、HTTP 状态、版本、大小、哈希与备注。

---

## 二、Chrome 渠道详情（主渠道）

扩展 ID：`medapdbncneneejhbgcjceippjlfkmkg`（清单中的 `update_url` = `https://clients2.google.com/service/update2/crx`，与实测一致）。

### 2.1 更新服务查询（机器可读，推荐）

```powershell
curl.exe -sS "https://clients2.google.com/service/update2/crx?response=updatecheck&prodversion=131.0.0.0&acceptformat=crx2,crx3&x=id%3Dmedapdbncneneejhbgcjceippjlfkmkg%26uc"
```

> 注意：`x` 参数是 URL 编码过的 `id=<扩展ID>&uc`（即 `id%3D<ID>%26uc`），不要拆成两个 query 参数。

实测 HTTP 200，返回 XML（节选，`codebase` 为带时效签名的 blob URL，**不要硬编码**）：

```xml
<gupdate xmlns="http://www.google.com/update2/response" protocol="2.0" server="prod">
  <app appid="medapdbncneneejhbgcjceippjlfkmkg" status="ok">
    <updatecheck codebase="https://clients2.googleusercontent.com/crx/blobs/.../MEDAPDBNCNENEEJHBGCJCEIPPJLFKMKG_3_6_33_0.crx"
                 fp="1.b9d6afb8580c53d49dc0c4bc185f4de2856ed6b2ad9328694c82529c467dd4d4"
                 hash_sha256="b9d6afb8580c53d49dc0c4bc185f4de2856ed6b2ad9328694c82529c467dd4d4"
                 size="12162263" status="ok" version="3.6.33"/>
  </app>
</gupdate>
```

* `version` = **3.6.33**；`size` = **12162263**；`hash_sha256` = **b9d6afb8580c53d49dc0c4bc185f4de2856ed6b2ad9328694c82529c467dd4d4**
* `prodversion=131.0.0.0` 只是更新服务的客户端版本号，任意现代 Chromium 版本均可（实测 131 得到最新 3.6.33）。

### 2.2 重定向下载 CRX

```powershell
curl.exe -sSL -o med-reader.crx "https://clients2.google.com/service/update2/crx?response=redirect&prodversion=131.0.0.0&acceptformat=crx2,crx3&x=id%3Dmedapdbncneneejhbgcjceippjlfkmkg%26uc"
```

实测链路：`302` → `https://clients2.googleusercontent.com/crx/blobs/.../MEDAPDBNCNENEEJHBGCJCEIPPJLFKMKG_3_6_33_0.crx` → `200`，`Content-Type: application/x-chrome-extension`，**12162263** 字节。

### 2.3 CRX 结构核对（CRX3）

| 项 | 实测值 |
|---|---|
| 文件头 | `Cr24`，version=3 |
| header 长度 | 1310 字节（含 protobuf 签名头） |
| ZIP 起始偏移 | 12 + 1310 = **1322**（文件头为 `PK\x03\x04` = `50 4B 03 04`） |
| 去签名后 ZIP | 可由 `Expand-Archive` 正常解压 |
| 解包 `manifest.json` | `version` = **3.6.33**，`version_name` = 3.6.33，`update_url` = `https://clients2.google.com/service/update2/crx`，`manifest_version` = 3 |
| 解包规模 | **36 个文件**，17,820,256 字节（解包到 `ext-3.6.33\`） |

### 2.4 Chrome Web Store 页面

* 带 slug（实测 200）：https://chromewebstore.google.com/detail/markdown-reader/medapdbncneneejhbgcjceippjlfkmkg?hl=en
* ID-only：https://chromewebstore.google.com/detail/medapdbncneneejhbgcjceippjlfkmkg （302 到带 slug 地址）
* 页面实测 `title`：`Markdown Reader - Chrome Web Store`；页面含 `Version 3.6.33`、`Updated November 7, 2026`、评分 4.6。
* 页面 HTML 内嵌的 manifest 也是 3.6.33；适合人工复核，不适合机器解析（会改版）。

---

## 三、Edge 渠道详情

扩展 ID：`djnplooklihmkcioemdjfcednfkpiodc`（注意：与 Chrome 的 ID 不同）。

* 页面（200）：https://microsoftedge.microsoft.com/addons/detail/markdown-reader/djnplooklihmkcioemdjfcednfkpiodc
* 详情 JSON（200）：`https://microsoftedge.microsoft.com/addons/getproductdetailsbycrxid/djnplooklihmkcioemdjfcednfkpiodc`
  * 实测 `name=Markdown Reader`，`version=3.6.24`，`crxId=djnplooklihmkcioemdjfcednfkpiodc`，`storeProductId=0RDCKBQ3KSSB`，`lastUpdateDate=1784644288.103`（= 2026-07-21 22:31:28 +08:00）。
* 更新服务基址：`https://edge.microsoft.com/extensionwebstorebase/v1/crx`（Microsoft 文档的 Edge 更新 URL；实测解包 manifest 的 `update_url` 也指向它）。
* 可用下载 URL（实测 302 → 200）：

```text
https://edge.microsoft.com/extensionwebstorebase/v1/crx?response=redirect&x=id%3Ddjnplooklihmkcioemdjfcednfkpiodc%26installsource%3Dondemand%26uc
```

* 实测结果：`302` → `http://msedgeextensions.f.tlu.dl.delivery.mp.microsoft.com/filestreamingservice/files/e5fb6cd1-3907-4d53-98f7-29aedbdb063b?...` → `200 application/x-chrome-extension`，**12162239** 字节，SHA-256 `b915759002ccbdb1c277b3290f455b9283dcdeb2dfb03e6f18f864d7d79e23ce`；CRX3 header=1309，解包 `manifest.version` = **3.6.24**，解包后 `manifest.update_url` = `https://edge.microsoft.com/extensionwebstorebase/v1/crx`。
* **坑**：`x` 参数若缺 `installsource=ondemand`（只写 `id%3D...%26uc`），实测各种组合均返回 HTTP 500（空 body）；必须带 `installsource=ondemand`。
* **版本落后**：Edge 3.6.24 < Chrome 3.6.33。需要最新功能请走 Chrome 通道的 CRX（同 Chromium 内核，但两商店审核/发布节奏不同）。
* 说明：`tools/fetch-latest-md-reader.ps1` 默认面向 Chrome 更新服务（请求参数固定 `x=id%3D<id>%26uc`），**未**对 Edge 做适配实测；Edge 请用上面的 curl/URL 手工获取。

---

## 四、Firefox 渠道详情

* AMO API（200）：`https://addons.mozilla.org/api/v5/addons/addon/markdown-reader-ext/`
  * `slug=markdown-reader-ext`，`name.en-US=Markdown Reader`，`current_version.version=2.17.1`，`last_updated=2026-07-24T05:06:01Z`
  * `file.url=https://addons.mozilla.org/firefox/downloads/file/4916489/markdown_reader_ext-2.17.1.xpi`
* XPI 实测：HTTP 200，`application/x-xpinstall`，**2,206,013** 字节；解包 `manifest.version=2.17.1`、`manifest_version=3`（注意 Firefox 用 `browser_specific_settings`，与 Chrome 包不同源）。
* 页面（200，但非浏览器 UA 只返回 Cloudflare Client Challenge，3,038 字节）：https://addons.mozilla.org/firefox/addon/markdown-reader-ext/

---

## 五、GitHub 与官网（仅作辅助/存档）

* 仓库：https://github.com/md-reader/md-reader （`Heroor/md-reader` 301 重定向至此）
* Releases：https://github.com/md-reader/md-reader/releases → 200，最新 release/tag 为 **v2.12.8**，没有 3.x 的 release 或资产（3.x 仅在 Chrome/Edge 商店分发）。
* Tags：https://github.com/md-reader/md-reader/tags → 200，最新 `v2.12.8`。
* GitHub REST API（`api.github.com/repos/Heroor/md-reader/releases` 等）在本次实测环境返回 **403 rate limit exceeded**（共享出口 IP 未认证限额），自动化请用 HTML 或带 token。
* 官网：https://md-reader.github.io → 200，仅外链 Chrome Web Store / Edge / Firefox / GitHub，无直接 zip/crx 下载。

---

## 六、一键获取脚本 `tools/fetch-latest-md-reader.ps1`

### 6.1 功能

1. 向 Chrome 更新服务发 `response=updatecheck`，解析最新 `version / codebase / size / hash_sha256`，把 XML 存为 `updatecheck.xml`。
2. 若缓存 CRX 的 SHA-256 与上游一致则复用，否则用 `response=redirect` 下载（先 `Invoke-WebRequest` 原生 HTTPS；受限环境下原生 TLS 失败时自动回退到内置 Node.js `https/http` 下载器，无第三方依赖）。
3. 校验 CRX 的 SHA-256 与大小（期望值取自 updatecheck XML）。
4. 解析 CRX 头（`Cr24`；支持 CRX3 的 protobuf 头与 CRX2 头），跳过签名头，流式写出 ZIP（并校验 `PK\x03\x04`）。
5. 解压到版本化目录 `ext-<version>\`，读取 `manifest.json` 并核对 `version` 与上游一致。
6. 输出 **版本号 / 文件数 / 路径 / SHA-256** 摘要，并写 `latest-release.json`（机器可读）。

### 6.2 参数

| 参数 | 默认值 | 说明 |
|---|---|---|
| `-OutputDirectory` | `(Join-Path ([IO.Path]::GetTempPath()) 'md-reader-latest')` | 输出根目录（默认位于系统临时目录下；CRX/ZIP/解包树/XML/摘要 JSON 都在其下） |
| `-ExtensionId` | `medapdbncneneejhbgcjceippjlfkmkg` | Chrome 扩展 ID |
| `-ProdVersion` | `131.0.0.0` | 传给更新服务的 `prodversion` |
| `-UpdateBaseUrl` | `https://clients2.google.com/service/update2/crx` | Chrome 更新服务地址 |
| `-BaselineVersion` | `3.6.34` | 仅用于摘要中提示「与基线相同/有新版本」（默认值为当前本地解锁版基线） |
| `-ForceDownload` | 关 | 忽略已缓存 CRX，强制重新下载 |

兼容 Windows PowerShell 5.1 与 PowerShell 7（pwsh）；脚本源码为纯 ASCII，PS 5.1 无需 BOM 也能正常解析。只读访问网络和用户 Chrome profile 无关，不会读写 `%LOCALAPPDATA%\Google\Chrome` 下任何文件。

### 6.3 用法示例

```powershell
# 以下命令在仓库根目录执行；默认输出到系统临时目录下的 md-reader-latest（%TEMP%\md-reader-latest）
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\fetch-latest-md-reader.ps1

# 指定输出目录（pwsh 7）
pwsh -NoProfile -File .\tools\fetch-latest-md-reader.ps1 -OutputDirectory "$env:TEMP\md-reader-latest"

# 强制重新下载
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\fetch-latest-md-reader.ps1 -ForceDownload
```

### 6.4 输出布局（默认目录 `%TEMP%\md-reader-latest\`）

```text
md-reader-3.6.33.crx        # 原始 CRX（3.6.33，12,162,263 字节，SHA-256 b9d6afb8...）
md-reader-3.6.33.zip        # 去掉 CRX3 签名头后的 ZIP
ext-3.6.33\                 # 解包树（36 个文件，含 manifest.json、dist\、_locales\、assets\、_metadata\）
updatecheck.xml             # 更新服务的原始 updatecheck 响应
latest-release.json         # 摘要：版本、哈希、大小、CRX 头长度、ZIP 偏移、文件数、路径、传输方式
```

### 6.5 实测记录（2026-12-30）

| 运行方式 | 结果 |
|---|---|
| Windows PowerShell 5.1（`-ForceDownload`） | 成功：`latestVersion=3.6.33`，CRX header=1310 / zipOffset=1322，36 文件，`transport=node-http`（受限沙箱 schannel 报 `SEC_E_NO_CREDENTIALS (0x8009030e)`，自动回退 Node 下载） |
| pwsh 7.6.11（`-ForceDownload`） | 成功：同上，`transport=node-http` |
| pwsh 7.6.11（缓存复用） | 成功：`transport=reused-cache`，`manifestVersion=3.6.33` |
| 哈希核对 | 下载 CRX SHA-256 = updatecheck `hash_sha256` = `b9d6afb8580c53d49dc0c4bc185f4de2856ed6b2ad9328694c82529c467dd4d4` |

> 若运行环境 PowerShell 原生 HTTPS 正常（普通桌面环境通常如此），脚本走 `Invoke-WebRequest`、不依赖 Node；仅当原生 TLS 失败时才需要 `node` 在 PATH 中。

### 6.6 实测最新版与已安装 3.6.33 的对比

* **上游最新 = 3.6.33，与已安装 3.6.33 相同**，当前无需更新。
* 将本次新下载解包树 `ext-3.6.33` 与已安装版本的解包快照（同 3.6.33，快照未入库）对比：
  * 文件数 **36 vs 37**：新解包仅 `_metadata\verified_contents.json`；快照另有 `_metadata\computed_hashes.json`（Chrome 安装时生成）。
  * `manifest.json` 语义相同，仅 Chrome 安装期差异：快照多 `key` 字段（公钥）、JSON 键顺序不同；两份 `content_scripts` 内容一致（共 2 项：Markdown/TXT 注入 `dist/content/style.css` + `dist/content/index.global.js`；auth 页注入 `dist/auth-bridge/index.global.js`）。
  * 8 个 `_locales\*/messages.json` 仅键顺序/缩进不同，语义一致。
  * `assets\logo.png` 字节不同（新解包 5,492 字节 vs 快照 11,693 字节，均为 512×512）。
  * 其余文件（包括全部 `dist\*.js`）哈希一致。

---

## 七、后续更新流程（下载 → diff → 重打解锁补丁 → 重打包 → 验证）

1. **下载最新版**：在仓库根目录运行 `.\tools\fetch-latest-md-reader.ps1`（默认输出目录为 `%TEMP%\md-reader-latest`，可用 `-OutputDirectory` 覆盖）。看摘要里的 `latestVersion` 与 `baseline` 比较（当前本地基线 3.6.34；文首渠道实测数据为 2026-12-30 快照）；若与当前本地基线 3.6.34 相同则结束。脚本也会在 `latest-release.json` 的 `baselineNote` 给出提示。
2. **解包产物就位**：新版本解包树位于 `<输出目录>\ext-<newVersion>\`（默认 `%TEMP%\md-reader-latest\ext-<newVersion>\`）。
3. **与当前基线 diff**：
   ```powershell
   # 文件级差异（文件名/大小/哈希）；两个目录按实际位置填写
   $old = '.\ext-3.6.33-orig'                          # 旧版解包树（需自行准备）
   $new = "$env:TEMP\md-reader-latest\ext-<newVersion>"  # 上一步脚本的默认输出目录
   # 可用 git diff --no-index 或任意目录比较工具；重点看 manifest.json 与 dist\*.js
   git diff --no-index --stat "$old" "$new"
   ```
   重点核对：`manifest.json`（权限/主机匹配/content_scripts 是否变化）、`dist\` 下打包 JS 的改动、`_locales`、`assets`。旧快照里的 `_metadata\computed_hashes.json` 是 Chrome 生成的校验清单，不参与功能 diff。
4. **把解锁补丁重打到新版**：以本仓库的解锁版（`unlocked-extension/` 与 `UNLOCKED-README.md` 记录的解锁点）为参照，将同样的解锁改动移植到 `ext-<newVersion>`：
   * 若解锁以 patch 文件维护：在解包树根目录 `git apply`（或 `patch -p1`）逐块应用；遇到上下文冲突时按新版的压缩代码人工定位对应函数/字符串并重新打点，保留解锁行为语义（如授权/登录校验解除、功能开关放开等），不要整文件用旧版覆盖（会丢失新版修复）。
   * 若解锁以脚本维护：按解锁任务说明对新解包树执行，并记录脚本输出。
   * 对比解锁前后 diff，确认只改了预期的解锁点，没有误改版本号/无关逻辑；在解锁版内核对 `manifest.json` 仍为 `<newVersion>`（除非有明确理由）。
5. **重打包**：
   * 用解包树重新压缩为 ZIP（`manifest.json` 位于 ZIP 根，而不是套一层目录）；
   * 生成可安装 CRX3（可用 Chrome 的打包扩展功能或团队现有打包脚本），或直接以「加载已解压的扩展程序」方式加载测试；
   * 产物命名/目录沿用版本号规则（如 `md-reader-<newVersion>-unlocked.crx`、`ext-<newVersion>-unlocked\`），放输出目录下（默认 `%TEMP%\md-reader-latest\`）。
6. **验证**：
   * 脚本/自检：解包树 `manifest.json` 的 `version` 与新版本一致；文件数与打包前一致；解锁点存在且只出现预期改动。
   * 浏览器加载：在独立 Chrome 测试配置（不要动用户真实 profile）加载解锁版，确认扩展可加载、无 manifest 报错、页面注入正常、解锁行为生效（按解锁验收用例）。
   * 回归：原版功能的快速验证（Markdown 渲染、目录、主题、复制等）不因合并新版而回退。
   * 记录：把本次实测版本、日期、SHA-256 更新到 `release-channels.json` 的 `verifiedAt` / `latestObservedVersion`（如渠道有变同时更新对应条目），必要时在 `LATEST-RELEASE.md` 顶部补充记录。

---

## 八、相关文件

* [release-channels.json](release-channels.json) — 各渠道机器可读登记（渠道、URL、扩展 ID、HTTP 状态、版本、大小、哈希、备注）
* [tools/fetch-latest-md-reader.ps1](tools/fetch-latest-md-reader.ps1) — 一键获取最新 Chrome CRX 并解包的脚本
* [UNLOCKED-README.md](UNLOCKED-README.md) — 3.6.34 解锁版安装、解锁清单与使用说明
* `unlocked-extension/`、`md-reader-3.6.34-unlocked.zip` — 3.6.34 解锁版解包目录与 ZIP 交付包（旧包 `md-reader-3.6.33-unlocked.zip` 保留为历史归档）
* 运行脚本后，输出目录（默认 `%TEMP%\md-reader-latest\`）下会生成 `latest-release.json`、`updatecheck.xml`、`md-reader-<version>.crx/.zip` 与 `ext-<version>/manifest.json`（例如 `ext-3.6.33/manifest.json`）；这些运行产物与已安装版本快照均未入库
