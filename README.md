# Scallop Clock

iPhone 主屏幕小号时钟。花边固定，秒点与对面的星期、日期每分钟一起转一圈。灵感来自 [Google Clock 的 Scallop 样式](https://9to5google.com/2021/10/12/material-you-google-clock-widgets/)。

| iOS 18.5 | iOS 26.2 | 试色页 |
| --- | --- | --- |
| ![浅色桌面](Previews/Home-iOS18.png) | ![深色表盘](Previews/Home-iOS26.png) | ![薄荷绿半透明](Previews/Mint.png) |

[查看桌面走时视频](Previews/ScallopClock.mp4) · [两种配色并排显示](Previews/Two-Clocks.png) · [透明外观](Previews/Clear.png) · [着色外观](Previews/Tinted.png)

## 安装到 iPhone

本地的 `dist/ScallopClock-1.0-unsigned.ipa` 是未签名 arm64 包。自签工具需同时签名主 App 和嵌入的 Widget 扩展，并保持扩展 Bundle ID 以主 App 的 ID 加点号开头。若工具只支持主 App，建议用下面的 Xcode 方式。


1. 用 Xcode 26.3 打开 `ScallopClock.xcodeproj`。首次打开需要联网，Swift Package Manager 会解析锁定的 ClockHandKit 0.1.2。App 和扩展最低支持 iOS 18.0。
2. 在项目 Build Settings 中把 `SCALLOP_BUNDLE_ID` 设为自己可用的唯一 ID。主 App 和扩展会共用这个前缀。给 `ScallopClock` 和 `ScallopClockWidget` 选择同一个签名团队，保留自动签名。
3. 选择 `ScallopClock` scheme 和目标 iPhone，运行一次。若设备要求启用开发者模式，请按设备提示操作。使用免费的 Personal Team 时，[描述文件七天后过期](https://developer.apple.com/help/account/basics/about-your-developer-account)，届时要重新签名安装。
4. 在手机上从桌面打开 App 一次。长按主屏幕空白处，选「编辑」→「添加小组件」，搜索 Scallop Clock。也可以长按 App 图标，选择小号组件。
5. 长按时钟，选「编辑小组件」。点击右侧的颜色或材质值即可更改。每个组件单独保存。点击组件打开相同样式的试色页，试色页只预览，不改动已添加的时钟。

## 实现与限制

- App 和扩展共用矢量表盘。App 用 TimelineView 按本地时间计算角度，预览背景为示意渐变。App 无需读取壁纸，也无需常驻后台。
- 扩展用 [ClockHandKit](https://github.com/giljihun/ClockHandKit/releases/tag/v0.1.2) 调用 WidgetKit 私有旋转效果。秒点和日期使用同一个旋转图层。Timeline 预排当前时间和接下来三个本地午夜，按日历计算以处理夏令时。
- 毛玻璃参考 [ClearAndBlurredWidgets](https://github.com/pookjw/ClearAndBlurredWidgets)，只在扩展内针对 ScallopClock 修改背景描述符。识别不到接口或归档失败时沿用系统原始结果。系统的着色、透明外观和辅助功能可能改变实际颜色。
- 仅供家庭自签使用。私有接口可能随系统更新失效，系统也会控制刷新频率。若出现指针静止，请先对照系统时钟，重新添加组件，并检查控制台的 com.clockhandkit 日志。不建议提交 App Store 或 TestFlight。

## 测试

- 在 `ScallopClock` scheme 按 ⌘U，检查配色链接、日期、时区、夏令时和指针角度。
- `HomeScreenChecks` 是独立的桌面 UI 测试，会修改测试设备的桌面和时钟外观。请在专用中英文 iPhone 模拟器使用，先运行 HomeScreenChecks.testInstallWidget，再运行 EditChecks.testChangeColorAndOpenPreview。AppearanceChecks.testAddAnother 验证并排添加，AppearanceChecks.testHomeScreenStyles 在 iOS 26 切换透明、色调和默认外观。
- 实际走时要在主屏幕观察。退出主 App 后对比两分钟以上的秒点与日期，切换桌面页再返回，确认指针追上当前时间。低电量模式、锁屏恢复和不同壁纸下的可读性建议在目标 iPhone 复核。


## 本机验证记录

- Xcode 26.3 和 iOS 26.2 SDK。未签名 arm64 Release 构建成功，IPA 已检查包含主程序、扩展和简体中文资源。
- iOS 18.5 和 26.2 模拟器各通过 5 组单元测试。主 App 结束运行后，两台模拟器的桌面分别采样超过两分钟，各 14 张截图中秒点位置均与截图时间相符，检查容差为两秒。
- iOS 18.5 验证并排添加、独立配色、深浅外观、切换桌面和点击时钟冷启动试色页。iOS 26.2 验证默认、透明、色调三种桌面外观。界面截图和录屏保存在 `Previews`。
- 时间跨日和时区偏移由单元测试覆盖。尚未验证实体机、iOS 27、实际锁屏恢复和低电量模式。
