# Time Perception Enhancement Software
[English](README.md) | [中文](README_zh.md)

With AI assistance, I built a time perception enhancement software from scratch that displays the proportion of current time in a day, as well as the proportion of today's date in the entire year.

The Yearly progress bar and Daily ring update in real-time, calculating and displaying percentages every second (as seen in the final few seconds). This is particularly beneficial for ADHD patients to enhance their time perception.

Currently available in four versions:
1. Web version: timePro.html, also accessible directly via this link: https://v0-time-tracker-huzhishan-huzhishans-projects.vercel.app/
2. Python version: timePro.py
3. Windows version: available for download through release.
4. iOS version: native SwiftUI app in `iOS/TimePro`.

The Windows version appears as a desktop widget when double-clicked, as shown below:
![ccc01117840c715b86a0736a87ac997](https://github.com/user-attachments/assets/1d534358-c667-4c91-a5ea-e6c693116fb0)

Click on this widget and press ESC to exit.

## iOS app

The iOS app is named **TimePro**. It shows the current local date and time, a yearly doughnut ring with quarter markers, a daily doughnut ring, both percentages to three decimal places, and remaining time for today and this year. Values refresh every second while the app is in the foreground. English and Simplified Chinese follow the system language. Home Screen and Lock Screen widgets show the same yearly and daily percentages.

The app does not use the network, accounts, or analytics.

### Build and run on the simulator

You need Xcode (this project was built with Xcode 27.2) and an iOS Simulator. No Apple ID is required for a simulator build.

1. Open `iOS/TimePro/TimePro.xcodeproj` in Xcode, or generate it with [XcodeGen](https://github.com/yonaskolb/XcodeGen):
   ```bash
   cd iOS/TimePro
   xcodegen generate
   ```
2. Select the **TimePro** scheme and an iPhone or iPad simulator.
3. Run with the Play button, or from Terminal:
   ```bash
   xcodebuild -project iOS/TimePro/TimePro.xcodeproj -scheme TimePro -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -configuration Debug CODE_SIGNING_ALLOWED=NO build
   ```
4. Deployment target is iOS 18.0. The Xcode project uses Automatic signing and does not commit a team ID or certificates. Simulator builds can skip code signing with `CODE_SIGNING_ALLOWED=NO`. Installing on a physical device or submitting to the App Store needs your own Apple developer account; select your team in Xcode.

To run the unit tests:
```bash
xcodebuild -project iOS/TimePro/TimePro.xcodeproj -scheme TimePro -destination 'platform=iOS Simulator,name=iPhone 18 Pro' CODE_SIGNING_ALLOWED=NO test
```

Donate or just give me A STAR :star: if you like this app:

Stripe:

<img src="https://github.com/user-attachments/assets/fa89f83b-8d9d-4635-b690-0833a25987aa" width="150" alt="buyMeACoffee">

支付宝（全名胡志善）：

<img width="150" alt="Jason" src="https://github.com/user-attachments/assets/1c4f3c54-129f-4cb3-8cf4-993925261fc0" />
