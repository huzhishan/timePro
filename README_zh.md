[English](README.md) | [中文](README_zh.md)

在AI辅助下，从零开始自己做了一个时间感知增强软件，能够显示当下时间占一整天的比例，以及今天日期占到全年的时间的比例。
Yearly的进度条和Daily的圆环会实时变动，每一秒都会计算一次百分比并显示出来（看最后几秒）。适用于ADHD患者增强自己对时间的感知。
目前有四个版本：
1. 网页版：timePro.html，也可以通过链接直接访问。link: https://v0-time-tracker-huzhishan-huzhishans-projects.vercel.app/
2. python版本：timePro.py
3. windows版本：通过release下载。
4. iOS 版本：位于 `iOS/TimePro` 的原生 SwiftUI 应用。
windows版本双击后看起来像一个桌面挂件，如下图所示：
![ccc01117840c715b86a0736a87ac997](https://github.com/user-attachments/assets/1d534358-c667-4c91-a5ea-e6c693116fb0)
点击这个挂件，按ESC键可以退出。

## iOS 应用

iOS 应用名为 **TimePro**。它会显示当前本地日期和时间、带季度刻度的年度进度圆环、每日进度圆环、精确到小数点后三位的百分比，以及今日与今年的剩余时间。应用在前台时每秒刷新。界面语言跟随系统，支持英文和简体中文（年度进度 / 每日进度）。主屏幕小组件和锁屏小组件显示同样的年度与每日百分比，对应 Windows 桌面挂件的用法。

应用不访问网络，也不需要账号，不含统计分析。

### 用 Xcode 在模拟器上运行

构建需要 Xcode（本项目使用 Xcode 27.2）和 iOS 模拟器。模拟器构建不需要 Apple ID。

1. 用 Xcode 打开 `iOS/TimePro/TimePro.xcodeproj`。若需要重新生成工程，可使用 [XcodeGen](https://github.com/yonaskolb/XcodeGen)：
   ```bash
   cd iOS/TimePro
   xcodegen generate
   ```
2. 选择 **TimePro** scheme，以及一台 iPhone 或 iPad 模拟器。
3. 点击运行，或在终端执行：
   ```bash
   xcodebuild -project iOS/TimePro/TimePro.xcodeproj -scheme TimePro -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -configuration Debug CODE_SIGNING_ALLOWED=NO build
   ```
4. 部署目标为 iOS 18.0。Xcode 工程使用 Automatic 签名，不提交 Team ID 或证书。模拟器构建可用 `CODE_SIGNING_ALLOWED=NO` 跳过签名。真机安装和提交 App Store 需要你自己的 Apple 开发者账号，在 Xcode 里选择自己的 Team 即可。

运行单元测试：
```bash
xcodebuild -project iOS/TimePro/TimePro.xcodeproj -scheme TimePro -destination 'platform=iOS Simulator,name=iPhone 18 Pro' CODE_SIGNING_ALLOWED=NO test
```

如果您喜欢这个app的话，请打赏或者给我点个小星星 :star: star就好:

Stripe:

<img src="https://github.com/user-attachments/assets/fa89f83b-8d9d-4635-b690-0833a25987aa" width="150" alt="buyMeACoffee">

支付宝（全名胡志善）：

<img width="150" alt="Jason" src="https://github.com/user-attachments/assets/1c4f3c54-129f-4cb3-8cf4-993925261fc0" />
