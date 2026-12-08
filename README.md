<p align="center">
  <img src="./App/Assets.xcassets/AppIcon.appiconset/icon_1024.png" width="112" alt="MyGo Music iOS 图标">
</p>

<h1 align="center">MyGo Music iOS</h1>

<p align="center">让音乐与歌词，在掌心继续流动。</p>

<p align="center">
  <a href="https://github.com/mojieniko/mygo-music-ios/releases/latest"><img src="https://img.shields.io/github/v/release/mojieniko/mygo-music-ios?style=flat-square&label=Release" alt="Latest release"></a>
  <a href="https://github.com/mojieniko/mygo-music-ios/blob/main/LICENSE"><img src="https://img.shields.io/github/license/mojieniko/mygo-music-ios?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-16.0%2B-8a72d6?style=flat-square" alt="iOS / iPadOS 16.0+">
  <img src="https://img.shields.io/badge/Swift-5.10-F05138?style=flat-square" alt="Swift 5.10">
</p>

<p align="center">
  <b>简体中文</b> | <a href="./README.en.md">English</a>
</p>

<p align="center">
  MyGo Music 的非官方 iOS / iPadOS 移植版。将插件生态、本地曲库、Apple Music 级大封面与歌词体验带到 Apple 移动设备，由社区独立维护。
</p>

## 界面预览

### iPhone（iOS 16 – 18）

<p align="center">
  <img src="./docs/screenshots/ios18-home.jpg" width="205" alt="iPhone iOS 16–18 首页">
  <img src="./docs/screenshots/ios18-player.jpg" width="205" alt="iPhone iOS 16–18 大封面播放页">
  <img src="./docs/screenshots/ios18-lyrics.jpg" width="205" alt="iPhone iOS 16–18 双语同步歌词页">
  <img src="./docs/screenshots/ios18-stage.jpg" width="205" alt="iPhone iOS 16–18 流光律动舞台">
</p>
<p align="center"><sub>iPhone（iOS 16 – 18）· 原生经典底栏、首页推荐与专辑墙、大封面播放页、双语同步歌词与流光律动舞台</sub></p>

### iPhone（iOS 26+ · Liquid Glass）

<p align="center">
  <img src="./docs/screenshots/ios26-home.jpg" width="205" alt="iPhone iOS 26+ Liquid Glass 首页">
  <img src="./docs/screenshots/ios26-player.jpg" width="205" alt="iPhone iOS 26+ 大封面播放页">
  <img src="./docs/screenshots/ios26-lyrics.jpg" width="205" alt="iPhone iOS 26+ 双语同步歌词页">
  <img src="./docs/screenshots/ios26-stage.jpg" width="205" alt="iPhone iOS 26+ 流光律动舞台">
</p>
<p align="center"><sub>iPhone（iOS 26+）· 原生适配 Liquid Glass 液态玻璃悬浮底栏、浮空迷你播放条、大封面播放页、双语歌词与流光律动舞台</sub></p>

### iPadOS（iPadOS 26+ · 宽屏分屏 & Liquid Glass）

<p align="center">
  <img src="./docs/screenshots/ipados-home.jpg" width="410" alt="iPadOS 横屏双联首页">
  <img src="./docs/screenshots/ipados-player.jpg" width="410" alt="iPadOS 横屏居中大封面播放页">
</p>
<p align="center">
  <img src="./docs/screenshots/ipados-lyrics.jpg" width="410" alt="iPadOS 横屏双栏同步歌词页">
  <img src="./docs/screenshots/ipados-stage.jpg" width="410" alt="iPadOS 横屏双栏流光律动舞台">
</p>
<p align="center"><sub>iPadOS（iPadOS 26+）· 原生 Liquid Glass 悬浮侧边栏、宽幅黑胶 Hero、满铺四列专辑墙与多列歌曲、三控键浮空迷你条、516pt 沉浸大封面与 41%:59% 双栏分屏歌词 / 60pt 流光舞台</sub></p>

## 核心特性

### 双代系统原生界面与 Apple Music 级动效
- **全系统形态适配**：基于原生 `UITabBarController` 与 `LNPopupController` 构建，同时深度适配 **iOS 16 – 18 经典原生底栏**、**iOS 26+ Liquid Glass 液态玻璃悬浮底栏与浮空迷你播放条**，以及 **iPadOS 18/26 原生侧边栏（`.tabSidebar`）、全线对齐宽屏首页与详情页、三控键迷你播放条及 41%:59% 左右双栏分屏布局**。
- **1:1 共享封面转场**：全屏大封面界面、专辑主色柔和渐变背景、纯 UIKit 驱动的高刚度弹簧共享封面展开与跟手下拉收起转场，以及封面与歌词面板间的丝滑切换。
- **高效交互细节**：迷你播放条支持左右横滑直接切换上 / 下一首（不影响播放控制按钮与耳机 3 秒回顶习惯）与长标题跑马灯滚动；列表封面纯内存瞬显结合磁盘异步补图，消除滚动掉帧；支持全站下拉刷新、列表左右滑动快捷操作与多选批量管理。
- **双语同步歌词与律动舞台**：高刷 `LazyVStack` 逐行 / 逐字双语同步歌词，内置多风格 **60fps 律动歌词舞台（流光等）**，支持拖动进度即时校准、歌词页快速定位播放及锁屏实时歌词，离线下载同步保存 `.translation.lrc` 独立译文。

### 高规格音频与稳健流式缓冲
- **本地代理流式缓冲**：内置 `AudioStreamProxy` 边下边播引擎，完整支持 HTTP 206 分段续传、文件末尾 416 边界处理与写入完整性校验，杜绝缓存污染与断流。
- **音频质量与透明路径**：动态展示当前曲目音频格式徽标（FLAC / MP3 / WAV / AAC / M4A 等）与实时音频信号路径，支持 Wi-Fi 与蜂窝网络独立音质策略。
- **完整听歌与播客能力**：支持无缝切歌（Gapless）、单曲 / 专辑离线下载与后台保活、睡眠定时、播客 `.spokenAudio` 语音模式与断点续播、曲目严格隔离的热评浏览以及将待播清单保存为歌单。

### 深度融入 iOS / iPadOS
- **系统媒体联动**：完整支持灵动岛、锁屏界面与控制中心播放控制及点击直达 App。
- **本地曲库与文件互通**：自动扫描系统「文件」App 中的共享目录，支持从其他应用直接用本 App 打开音频文件或 `.zip` 插件包。
- **系统级快捷体验**：支持 Spotlight 搜索恢复播放、桌面图标长按快捷方式（Quick Actions）、外接键盘全局快捷键（`⌘P` / `⌘←` / `⌘→` / `⌘F`），并针对 iPhone 竖屏与 iPad 全方向旋转做原生适配。

### 现代化插件生态与个性外观
- **原生与 TypeScript 插件引擎**：内置 JavaScriptCore 引擎与 TypeScript 自动转译支持（兼容 ESM 默认导出与别名导入），配合独立隔离的 Web 登录会话安全接入在线音源；可用内容完全取决于用户自行配置的插件。
- **个性外观定制**：支持浅色 / 深色 / 跟随系统外观、5 套主题强调色，并支持在 **设置 → 外观** 中一键动态切换 **MyGo Music / Apple Music** 桌面图标。

## 下载与侧载安装

前往 [Releases](https://github.com/mojieniko/mygo-music-ios/releases/latest) 下载最新的 `MyGoMusic.ipa`（最低系统要求：**iOS 16.0 / iPadOS 16.0**）。由于本应用未上架 App Store，你可以根据自己的设备环境选择以下任意一种侧载方式安装：

### 方式一：TrollStore（巨魔）安装（推荐，永久免重签）
适用于支持 [TrollStore](https://github.com/opa334/TrollStore) 的设备（如 iOS 16.0 – 16.6.1 / 17.0 或已越狱设备）：
1. 在 iPhone / iPad 上下载最新的 `MyGoMusic.ipa`。
2. 通过系统「分享」菜单选择 **TrollStore** 直接安装即可，无需 7 天续签。
3. 若覆盖升级后遇到图标或灵动岛跳转缓存异常，打开 TrollStore → **Settings** → 点击一次 **Refresh App Registrations** 即可恢复。

### 方式二：电脑侧载工具安装（免越狱，通用 iOS 16+）
适用于未越狱的标准 iOS / iPadOS 设备，使用免费 Apple ID 签名需每 7 天续签一次（付费开发者账号有效期为 1 年）：

- **Sideloadly（Windows / macOS，上手最简单）**
  1. 在电脑安装 [Sideloadly](https://sideloadly.io/) 并使用数据线连接 iPhone / iPad。
  2. 将 `MyGoMusic.ipa` 拖入 Sideloadly，输入 Apple ID 后点击 **Start** 开始签名安装。
  3. 首次打开前，前往设备 **设置 → 通用 → VPN 与设备管理**，信任你的开发者证书；若系统提示需要开启开发者模式，请在 **设置 → 隐私与安全性 → 开发者模式** 中开启并重启。
- **AltStore / SideStore（支持自动续签）**
  1. 参考 [AltStore](https://altstore.io/) 或 [SideStore](https://sidestore.io/) 官方指南在设备上安装商店端。
  2. 将 `MyGoMusic.ipa` 保存到系统「文件」App，在 AltStore / SideStore 的 **My Apps** 页面点击左上角 `+` 导入安装（SideStore 配置完成后可在设备端免电脑续签）。
- **其他签名工具（如 Feather / 爱思助手 / 轻松签等）**
  - 直接导入 `MyGoMusic.ipa` 并使用自有证书签名安装即可。

> [!TIP]
> 使用侧载工具重签时，建议保留默认 `Bundle ID`（`com.egoist.mygomusic.ios`）或保持签名工具自动同步 `Entitlements`，以确保灵动岛点击跳转、设置内切换桌面图标以及外部文件直开等系统能力正常工作。

## 从源码运行与打包

需要安装 Xcode 的 macOS 环境：

```bash
git clone https://github.com/mojieniko/mygo-music-ios.git
cd mygo-music-ios
```

- **在 Xcode 中运行**：打开 `MyGoMusic.xcodeproj`，在 `Signing & Capabilities` 中选择你的开发团队后连接设备或模拟器运行。
- **一键命令行打包 IPA**：
  ```bash
  ./build-ipa.sh
  ```
- **运行核心验证器与单元测试**：
  ```bash
  swift run MyGoMusicVerifier && swift test
  ```

## 项目关系

本项目是 [MyGo Music](https://github.com/egoist/mygo-music) 的社区 iOS / iPadOS 移植版，与上游作者及任何音乐服务平台均无隶属或官方合作关系。音乐内容由用户自行配置的插件或本地文件提供。

## 许可

本项目以 [AGPL-3.0](./LICENSE) 许可发布。
