# 青禾校园 · 网站版

> **在线访问：<https://zzyyff10086.github.io/qinghe-campus/>**
>
> **备用访问：<https://qinghe-campus.surge.sh/>**

「青禾校园」课程实训项目的静态网站，包含应用介绍页和 Android APK 下载。纯 HTML/CSS，无框架、无外部依赖。

## 目录结构

```
QingheCampus-Site/
├─ index.html                 介绍页（图标、标题、简介、六大功能卡片、下载按钮）
├─ favicon.svg                浏览器标签页图标
├─ QingheCampus-v1.0.0.apk    Android 安装包（约 59 KB）
├─ serve.ps1                  零依赖本地 Web 服务器（PowerShell）
├─ 启动网站.cmd               双击启动并自动打开浏览器
├─ 公网分享.cmd               一键生成临时公网地址（cloudflared）
├─ 更新网站.cmd               提交并推送更新到 GitHub Pages
├─ publish-surge.ps1          发布到 Surge.sh 备用站
├─ 发布备用站.cmd             双击发布 Surge.sh 备用站
└─ README.md
```

## 本地预览

双击 `启动网站.cmd`，浏览器会自动打开 <http://localhost:8787/>。

也可以手动运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\serve.ps1 -Port 8787
```

- 本机访问：<http://localhost:8787/>
- 局域网访问：同一 Wi-Fi 下的手机/电脑打开 `http://<本机IP>:8787/`（首次运行如弹出防火墙提示，请允许专用网络访问）

停止服务：在窗口内按 `Ctrl+C`，或直接关闭窗口。

## 临时公网分享

双击 `公网分享.cmd`，脚本会启动本地服务并调用 `cloudflared` 生成一个
`https://xxxx.trycloudflare.com` 地址。把该地址发给别人即可访问。

如果换一台电脑使用，先安装 cloudflared：

```powershell
winget install --id Cloudflare.cloudflared -e
```

注意：该地址是**临时**的，关闭窗口或电脑休眠后失效，重新运行会得到新地址。
适合课堂演示、临时发给同学试用。

## 永久部署（任选一种，均免费）

### 方案 A：Netlify Drop（最简单，无需命令行）

1. 打开 <https://app.netlify.com/drop>
2. 把整个 `QingheCampus-Site` 文件夹拖进页面（可先删除 `.tools` 文件夹）
3. 等待上传完成，得到 `https://随机名.netlify.app` 地址
4. 在站点设置里可改名、绑定自己的域名

### 方案 B：GitHub Pages

1. 在 GitHub 新建仓库，把本目录文件推送到 `main` 分支（`.tools/` 已在 `.gitignore` 中忽略）
2. 仓库 **Settings → Pages → Build and deployment** 选择 `Deploy from a branch`
3. 分支选 `main`、目录选 `/ (root)`，保存
4. 一两分钟后访问 `https://<用户名>.github.io/<仓库名>/`

### 方案 C：Cloudflare Pages

1. 登录 <https://dash.cloudflare.com/> → **Workers & Pages → Create → Pages → Upload assets**
2. 上传本目录（不含 `.tools`），部署后得到 `https://<项目名>.pages.dev`

### 方案 D：Vercel

1. 登录 <https://vercel.com/> → **Add New → Project**
2. 导入 Git 仓库或直接上传目录，Framework Preset 选 **Other**
3. 部署后得到 `https://<项目名>.vercel.app`

## 自定义

- 文案、颜色、卡片内容都在 `index.html` 内，直接编辑即可。
- 主题色变量位于 `<style>` 顶部的 `:root`：`--green`、`--green-deep` 等。
- 替换 APK 时，保持文件名 `QingheCampus-v1.0.0.apk` 不变，或同步修改下载按钮的 `href`。
- 下载按钮当前指向 QQ 文件分享链接 <https://qfile.qq.com/q/zXfHxBRB4I>；仓库内的 APK 作为备用，网站仍在原地址托管。
- 如需改用仓库内直链下载，把按钮的 `href` 改回 `QingheCampus-v1.0.0.apk` 即可。

## 更新线上网站

修改文件后，双击 `更新网站.cmd`，输入一句更新说明并回车，脚本会自动提交并推送。
GitHub Pages 通常 1 分钟内自动重新发布，刷新线上地址即可看到变化。

如果 GitHub 访问不稳定，可双击 `发布备用站.cmd`，把同样的内容发布到
Surge.sh 备用地址：<https://qinghe-campus.surge.sh/>

## 说明

- APK 为本地自签名安装包，仅用于课程实训演示；安装时需在手机上允许“安装未知应用”。
- 页面不依赖任何 CDN、字体或第三方脚本，断网环境下也能正常打开（APK 下载除外）。
