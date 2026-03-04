##  XPayment

集成Pai和Lanton支付的SDK.

### 如何集成SDK?
该项目使用SPM(Swift Package Manager)集成, 操作步骤如下:
    - 1. 打开您的Xcode工程
    - 2. 选择 `File` -> `Add Package Dependencies`
    - 3. 在页面中输入仓库地址: `https://github.com/tuanzhi2026/xpayment-ios.git`
    - 4. 选中`xpayment-ios`, 并且选择您所需的版本后集成

### 如何使用该SDK?
XPayment SDK使用非常简单, 在您需要使用的`.swift`文件中按以下步骤操作:

1. 添加白名单:
    - a. 在`Info.plist`文件中, 新增项 `LSApplicationQueriesSchemes`
    - b. 选项中添加白名单值, 支持`Pai`就添加 `paipay`, 支持`Lanton`就添加 `lanton`

2. 导入SDK
```swift
import XPayment
```

3. 发起支付
```swift
let parameters = [
    "orderId": "xxxxxx",
    "symbol": "USD",
    "amount": "1.0",
    "to": "YOUR_APP_NAME_OR_OTHERS"
]
do {
    try XPay.shared.launch(.pai, parameters: parameters)
} catch {
    print("\(error)")
}
```
