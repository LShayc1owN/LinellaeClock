# LinellaeClock

LinellaeClock 是一款受 Material You 启发的 iPhone 主屏幕时钟组件，支持 iOS 18.0 及以上版本。目前提供 Scallop 花边表盘，后续计划加入更多样式。十二瓣花边标出整点，圆点代替秒针。星期和日期始终在圆点对面，和它一起沿表盘外缘每分钟转一圈。

[![主屏幕上并排的两只时钟，左边是纯色蜜桃粉，右边是半透明薄荷绿](Previews/Two-Clocks.png)](Previews/LinellaeClock.mp4)

[观看 12 秒走时实录](Previews/LinellaeClock.mp4) · [iOS 18.5 浅色桌面](Previews/Home-iOS18.png) · [iOS 26.2 深色桌面](Previews/Home-iOS26.png)

截图和录屏拍摄于更名前，画面中的应用名称为旧名称。

## 添加和换色

1. 安装后打开一次 App。长按主屏幕空白处，轻点「编辑」→「添加小组件」，搜索 **LinellaeClock**，添加小号时钟。App 右上角的问号也能打开[添加指南](Previews/Guide.png)。
2. **轻点时钟**，在 App 里预览这只时钟的配色和材质。试色不会改动桌面上的时钟。
3. **长按时钟**，选择「编辑小组件」，轻点「配色」或「表盘材质」右侧的选项即可更改。每只时钟单独保存设置。

五种配色都可以搭配纯色或半透明表盘，共 10 种组合。默认是[纯色蜜桃粉](Previews/Peach.png)，还可选薰衣草紫、薄荷绿、雾霾蓝和奶油黄。

| 在 App 中试色 | 在主屏幕编辑小组件 | 选择配色 |
| :---: | :---: | :---: |
| ![试色页选中薄荷绿和半透明](Previews/Mint.png) | ![小组件编辑面板中的配色和表盘材质](Previews/Edit-Widget.png) | ![五种配色，当前选中薄荷绿](Previews/Colors.png) |

<details>
<summary>查看深浅配色和 iOS 26 主屏幕外观</summary>

| 薄荷绿 · 浅色 | 薄荷绿 · 深色 | 蜜桃粉 · 深色 |
| :---: | :---: | :---: |
| ![浅色外观下的薄荷绿时钟](Previews/Widget-Mint.png) | ![深色外观下的薄荷绿时钟](Previews/Widget-Dark.png) | ![深色蜜桃粉表盘特写](Previews/ClockFace-Home.png) |

「半透明」只改变表盘的透明度。iOS 26 主屏幕的「透明」和「色调」会同时改变图标和小组件的外观。开启「降低透明度」后，时钟会采用纯色表盘。

| 默认 | 透明 | 色调 |
| :---: | :---: | :---: |
| ![iOS 26 默认图标和时钟](Previews/Home-iOS26.png) | ![主屏幕自定义面板选中透明](Previews/Clear.png) | ![主屏幕自定义面板选中蓝色色调](Previews/Tinted.png) |

</details>

## 安装到 iPhone

项目使用 WidgetKit 私有接口，仅供个人或家庭自签使用。系统更新可能影响走时或背景效果，不建议提交到 App Store 或 TestFlight。

1. 用 Xcode 26.3 打开 [LinellaeClock.xcodeproj](LinellaeClock.xcodeproj)。首次构建需要联网下载项目锁定的 ClockHandKit 0.1.2。
2. 在项目的 **Build Settings** 中将 `LINELLAE_BUNDLE_ID` 改为自己的唯一标识符。扩展会自动追加 `.Widget`。
3. 在 **Signing & Capabilities** 中，为 `LinellaeClock` 和 `LinellaeClockWidget` 选择同一个签名团队，保留自动签名。
4. 选择 `LinellaeClock` scheme 和目标 iPhone，按 ⌘R 运行。如设备提示，请启用开发者模式。使用免费 Personal Team 时，[描述文件会在 7 天后过期](https://developer.apple.com/help/account/basics/about-your-developer-account)，届时需重新签名安装。

如果使用本地生成的 `dist/LinellaeClock-1.0-unsigned.ipa`，请同时签名主 App 和嵌入的 Widget 扩展。扩展的 Bundle ID 必须以主 App 的 ID 加点号开头。仓库不包含这个安装包。

默认主 App Bundle ID 为 `com.lshayc1own.LinellaeClock`，扩展为 `com.lshayc1own.LinellaeClock.Widget`，预览链接使用 `linellaeclock://preview`。从旧版迁移时，iOS 会将此 Bundle ID 识别为新 App，需要重新添加桌面组件。

## 实现

- App 和小组件共用 [SwiftUI 表盘](Shared/ClockFace.swift)，设计灵感来自 [Google Clock 的 Scallop 样式](https://9to5google.com/2021/10/12/material-you-google-clock-widgets/)。App 用 `TimelineView` 显示本地时间，试色时使用渐变背景，无需读取手机壁纸。
- 小组件通过 [ClockHandKit](https://github.com/giljihun/ClockHandKit/releases/tag/v0.1.2) 旋转指针，秒点与日期共用同一图层。主 App 无需常驻后台。[组件时间线](Widget/LinellaeClockWidget.swift)按本地日历预先计算未来三个午夜的更新时间，以适应夏令时切换。
- [毛玻璃背景](Widget/WidgetBackground.m)参考 [ClearAndBlurredWidgets](https://github.com/pookjw/ClearAndBlurredWidgets)，仅作用于本项目的小组件。接口不可用或处理失败时沿用系统背景。

## 测试与验证

在 Xcode 中选择 `LinellaeClock` scheme，按 ⌘U 运行[单元测试](Tests/ClockTests.swift)。iOS 18.5 和 26.2 模拟器均通过 5 组测试，覆盖预览链接、无效参数、本地日期、指针角度与夏令时跨日。

主 App 退出后，在两台模拟器上每隔 10 秒截一次主屏幕，各采样 14 次。28 张截图中，秒点指示的时间与采样时间的偏差都在 2 秒以内。尚未在实体机或 iOS 27 上验证，也未测试锁屏恢复和低电量模式。

<details>
<summary>复测桌面交互和走时</summary>

`HomeScreenChecks` 会改动桌面布局和外观。请在专用的中文或英文 iPhone 模拟器上依次运行以下用例。

1. `HomeScreenChecks.testInstallWidget` 添加小号时钟。
2. `EditChecks.testChangeColorAndOpenPreview` 更换配色和材质，检查点击时钟能否打开对应的试色页。
3. `AppearanceChecks.testAddAnother` 验证并排添加第二只时钟。
4. `AppearanceChecks.testHomeScreenStyles` 在 iOS 26 上切换透明、色调和默认外观。

退出 App 后，对照系统时间观察秒点和日期至少两分钟，再切换桌面页并返回。如果指针停住，先尝试重新添加组件，再查看控制台中 `com.clockhandkit` 的日志。

</details>
