# NinebotKey（蓝牙钥匙模板）

这是一个最小的 SwiftUI iOS 项目，用来验证「GitHub Actions 无 Mac 构建 unsigned IPA」这条流水线。

## 重要边界

- 本模板**仅用于连接你自己拥有并授权的车辆**。
- 当前代码**不包含任何真实解锁指令**。`BluetoothManager.swift` 中的 service UUID、characteristic UUID 和指令都是占位符，需要你在取得自己车辆的合法协议资料后自行填写。
- 本项目不提供、也不鼓励任何绕过他人车辆锁闭或防盗机制的操作。

## 目录内容

- `project.yml`：xcodegen 配置，CI 中自动生成 `NinebotKey.xcodeproj`
- `NinebotKey/`：SwiftUI 源码与蓝牙通信模板
- `.github/workflows/build-unsigned-ipa.yml`：构建并上传 unsigned IPA 的 GitHub Actions 工作流

## 推送到 GitHub

在 `ninebotkey` 文件夹里打开 Git Bash，依次执行：

```bash
git init
git add .
git commit -m "NinebotKey v1.0"
git branch -M main
git remote add origin https://github.com/yucan953/NinebotKey.git
git push -u origin main
```

推送成功后，在 GitHub 仓库的 **Actions** 页等待 `Build unsigned IPA` 运行完成，再到运行详情页底部 **Artifacts** 下载 `NinebotKey-unsigned-ipa`，解压得到 `NinebotKey-unsigned.ipa`。

## 填写你自己的协议

打开 `NinebotKey/BluetoothManager.swift`，按你车辆的合法协议文档修改：

1. `serviceUUID`：替换为你车辆蓝牙服务的 UUID
2. `writableCharacteristicUUID`：替换为可写特征值的 UUID
3. `sendUnlockCommand()` 中按协议构造 `Data` 并调用 `writeValue`

改完后重新 push，GitHub Actions 会重新构建出包含你协议的 IPA。

## 安装说明

`unsigned.ipa` 不能直接从 App Store 安装，需要用 Sideloadly / AltStore 等工具配合你自己的 Apple ID 签名后侧载；免费 Apple ID 签名通常 7 天有效，届时需要重新签名。
