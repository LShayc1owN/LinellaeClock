# LinellaeClock

Google Clock 这个造型真的有点神经。把它放到 iOS 主屏幕后，和一排一本正经的系统图标放在一起，反而更好笑了。LinellaeClock 把这种违和感认真做成了一个时钟组件，支持 iOS 18.0 及以上版本，提供花边、大数字、日期窗和四叶草四款表盘，每款都可切换实心和空心。

![花边、大数字、日期窗、四叶草四款表盘与实心、空心指针组合](Previews/DialCombinations.png)

上图从上到下依次为全实心、仅指针空心、仅表盘空心和全空心。指针还可以选「原版」，保留日期窗款的空心时针与实心分针。

花边款的日期和秒点始终相对。选择「指针与日期位置」里的「内」，就能让它们沿表盘内侧转动。大数字款用 12、3、6、9 标出四个方向，日期窗款在三点钟位置显示当天日期，四叶草款只保留三根指针。

[![主屏幕上并排的两只时钟，左边是纯色蜜桃粉，右边是半透明薄荷绿](Previews/Two-Clocks.png)](Previews/LinellaeClock.mp4)

[观看 12 秒走时实录](Previews/LinellaeClock.mp4) · [iOS 18.5 浅色桌面](Previews/Home-iOS18.png) · [iOS 26.2 深色桌面](Previews/Home-iOS26.png)

部分桌面截图和录屏拍摄于更名前，画面中仍显示旧名称。

## 添加和换色

1. 安装后打开一次 App。长按主屏幕空白处，轻点「编辑」→「添加小组件」，搜索 **LinellaeClock**，添加小号时钟。App 右上角的问号也能打开[添加指南](Previews/Guide.png)。
2. **轻点时钟**，在 App 里预览表盘和配色。更改预览不会影响桌面上的时钟。
3. **长按时钟**，选择「编辑小组件」，在「表盘」里选好款式，再分别设置「空心表盘」和「指针样式」。每只时钟单独保存设置。

每款表盘都能搭配纯色或半透明材质，也可以用「莫奈」自定义配色。默认是[纯色蜜桃粉](Previews/Peach.png)，还可选薰衣草紫、薄荷绿、雾霾蓝和奶油黄。

### 莫奈配色

在 App 中轻点「自由调色」旁的色环，自由选择基准色，也可以轻点「照片取色」选择一张图片。App 会从缩略图提取主题色，分别为浅色和深色外观生成表盘、指针和文字颜色。取色在本机完成，App 只记住最近使用的莫奈色值，不保存照片。

轻点配色右侧的六位色值即可复制。在主屏幕长按目标时钟，选择「编辑小组件」→「配色」→「莫奈」，将色值粘贴到「莫奈色值」。每只时钟可以使用不同的颜色，之后在 App 里试色不会改变已设置的时钟。

### 走时与位置

「指针走时」默认选「跳转」，秒针每秒前进一格。改选「连续平滑」可让秒针连续转动。花边表盘以圆点表示秒针，日期和圆点同步移动。「指针与日期位置」可选「内」「中间」「外」，默认为原有的「中间」。切换位置会同时调整指针长度、秒点和日期到圆心的距离。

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

1. 用 Xcode 26.3 打开 [LinellaeClock.xcodeproj](LinellaeClock.xcodeproj)。首次构建需要联网下载项目锁定的 ClockHandKit 0.1.2 和 PaletteColor 0.3.0。
2. 在项目的 **Build Settings** 中将 `LINELLAE_BUNDLE_ID` 改为自己的唯一标识符。扩展会自动追加 `.Widget`。
3. 在 **Signing & Capabilities** 中，为 `LinellaeClock` 和 `LinellaeClockWidget` 选择同一个签名团队，保留自动签名。
4. 选择 `LinellaeClock` scheme 和目标 iPhone，按 ⌘R 运行。如设备提示，请启用开发者模式。使用免费 Personal Team 时，[描述文件会在 7 天后过期](https://developer.apple.com/help/account/basics/about-your-developer-account)，届时需重新签名安装。

如果使用本地生成的 `dist/LinellaeClock-1.0-unsigned.ipa`，请同时签名主 App 和嵌入的 Widget 扩展。扩展的 Bundle ID 必须以主 App 的 ID 加点号开头。仓库不包含这个安装包。

默认主 App Bundle ID 为 `com.lshayc1own.LinellaeClock`，扩展为 `com.lshayc1own.LinellaeClock.Widget`，预览链接使用 `linellaeclock://preview`。从旧版迁移时，iOS 会将此 Bundle ID 识别为新 App，需要重新添加桌面组件。

## 实现

- [照片取色](App/PhotoSeed.swift)使用 [PaletteColor](https://github.com/iheanyi/swift-palettecolor/tree/0.3.0) 量化和筛选颜色。[莫奈配色](Shared/MonetSeed.swift)按 HCT 色相、彩度和明度生成不同用途的颜色。组件只需一个六位 sRGB 色值，无需配置 App Groups。
- App 和小组件共用 [SwiftUI 表盘](Shared/ClockFace.swift)，设计灵感来自 [Google Clock 的 Scallop 样式](https://9to5google.com/2021/10/12/material-you-google-clock-widgets/)。App 用 `TimelineView` 显示本地时间，试色时使用渐变背景，无需读取手机壁纸。
- 小组件通过 [ClockHandKit](https://github.com/giljihun/ClockHandKit/releases/tag/v0.1.2) 旋转指针，秒点与日期共用同一图层。主 App 无需常驻后台。[组件时间线](Widget/LinellaeClockWidget.swift)按本地日历预先计算未来三个午夜的更新时间，以适应夏令时切换。
- [毛玻璃背景](Widget/WidgetBackground.m)参考 [ClearAndBlurredWidgets](https://github.com/pookjw/ClearAndBlurredWidgets)，仅作用于本项目的小组件。接口不可用或处理失败时沿用系统背景。

## 测试与验证

在 Xcode 中选择 `LinellaeClock` scheme，按 ⌘U 运行[单元测试](Tests)。测试覆盖预览链接、无效参数、本地日期、走时与位置、夏令时跨日、照片取色和深浅色对比度。

早期连续走时版本在两台模拟器上每隔 10 秒截一次主屏幕，各采样 14 次。28 张截图中，秒点指示的时间与采样时间的偏差都在 2 秒以内。尚未在实体机或 iOS 27 上验证，也未测试锁屏恢复和低电量模式。

<details>
<summary>复测桌面交互和走时</summary>

`HomeScreenChecks` 会改动桌面布局和外观。请在专用的中文或英文 iPhone 模拟器上依次运行以下用例。

1. `HomeScreenChecks.testInstallWidget` 添加小号时钟。
2. `EditChecks.testChangeColorAndOpenPreview` 更换配色和材质，检查点击时钟能否打开对应的试色页。
3. `AppearanceChecks.testAddAnother` 验证并排添加第二只时钟。
4. `AppearanceChecks.testHomeScreenStyles` 在 iOS 26 上切换透明、色调和默认外观。

退出 App 后，对照系统时间观察秒点和日期至少两分钟，再切换桌面页并返回。如果指针停住，先尝试重新添加组件，再查看控制台中 `com.clockhandkit` 的日志。

</details>
