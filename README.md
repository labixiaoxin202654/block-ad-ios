# Block Ad（iOS 去广告，可自签）

SwiftUI 原生 App，未签名 IPA，用 SideStore / AltStore 自签安装。

## 功能边界（如实说明）
- **App 本身**：Safari 内容拦截器扩展，拦 Safari 网页里的广告域名（穿山甲、优量汇、快手、百度、Sigmob/Mintegral/Unity/AppLovin 等 30 条规则）。
- **全 App 拦截（红果开屏/插播等）靠加密 DNS 描述文件**，不是靠 App 本身。App 内「配置文件 → 安装/同步」填入你的 DoH 描述文件链接即可一键安装。把默认占位换成自己的 `.mobileconfig` 地址。
- 没做 NetworkExtension packet tunnel：那需要付费开发者 entitlement，免费自签大概率用不了，所以用 DNS 描述文件替代，不占 VPN 位。
- 看广告解锁/领金币类广告走内容接口，拦不了。

## 自签安装
1. SideStore / AltStore 导入 `BlockAd-unsigned.ipa`，用自己的 Apple ID 签名安装（免费证书 7 天续签）。
2. 设置 → 通用 → VPN 与设备管理 → 信任开发者。
3. 设置 → Safari 浏览器 → 扩展 → 打开「Block Ad 拦截器」。
4. 打开 App → 配置文件 → 安装/同步 → 填描述文件链接 → Safari 打开安装 → 设置里确认安装。

## 构建
GitHub Actions macos runner + XcodeGen，`CODE_SIGNING_ALLOWED=NO` 打包未签名 IPA，见 `.github/workflows/build.yml`。
