//
//  XPay.swift
//  XPay
//
//  Created by a on 2026/3/2.
//

import UIKit
import Foundation

/// XPay 支持Pai和Lanton支付的SDK
///
/// - Note 需要配置应用白名单 `paipay` 和 `lanton`
@MainActor
public class XPay {
    
    /// 调起App应用用于支付
    public enum PaymentApp: CustomStringConvertible {
        case pai
        case lanton
        
        public var description: String {
            switch self {
            case .pai: return "Pai"
            default: return "Lanton"
            }
        }
        
        fileprivate var scheme: String {
            switch self {
            case .pai: return "paipay"
            default: return "lanton"
            }
        }
        
        fileprivate var tryScheme: String {
            switch self {
            case .pai: return "paipay://"
            default: return "lanton://"
            }
        }
    }
    
    /// SDK发生任何错误时, 会抛出异常信息, 该信息为[Exception]实例对象
    public struct Exception: Error, CustomStringConvertible {
        init(code: Int, message: String) {
            self.code = code
            self.message = message
        }
        
        fileprivate let code: Int
        fileprivate let message: String
        public var description: String { message }
    }
    
    /// 单例
    public static let shared = XPay()
    
    /// 不允许私自初始化, 请使用 [XPay.shared]
    private init() {}
    
    /// 发起支付
    ///
    ///  - Parameters
    ///     - app: 需要调用用于支付的应用, 支持Pai和Lanton
    ///     - parameters: 发起支付的参数, 必传字段包含`orderId`, `symbol`, `amount`, `to`; 可选字段有`appReturnUrl`
    public func launch(_ app: PaymentApp, parameters: [String: Any]) throws {
        guard isAppInstalled(app) else {
            throw Exception(code: 1, message: "\(app) App未安装")
        }
        try checkParameters(parameters, for: app)
        
        /// TODO: auto filled app scheme
        // var args = parameters
        // if !args.contains(where: {$0.key == "appReturnUrl"}), let appScheme = findAppScheme() {
        //     args["appReturnUrl"] = appScheme
        // }
        // UIApplication.shared.open(grouped(args, for: app))
        UIApplication.shared.open(grouped(parameters, for: app))
    }
}

fileprivate extension XPay {
    func isAppInstalled(_ app: PaymentApp) -> Bool {
        if let url = URL(string: app.tryScheme) {
            return UIApplication.shared.canOpenURL(url)
        }
        return false
    }
    
    func checkParameters(_ parameters: [String: Any], for app: PaymentApp) throws {
        let requiredKeys = ["orderId", "symbol", "amount", "to"]
        var index = 0;
        while (index < requiredKeys.count) {
            let key = requiredKeys[index]
            guard let _ = parameters[key] else {
                throw Exception(code: 2, message: "调起\(app)应用支付时, \(key)参数必传")
            }
            index += 1
        }
    }
    
    func getAppScheme() -> String? {
        guard let urlTypes = Bundle.main.infoDictionary?["CFBundleURLTypes"] as? [[String: Any]],
                let first = urlTypes.first,
                let schemes = first["CFBundleURLSchemes"] as? [String],
                !schemes.isEmpty
        else {
            return nil
        }
        return schemes.first
    }
    
    func grouped(_ parameters: [String: Any], for app: PaymentApp) -> URL {
        let parameterKeyValues = parameters.map({ "\($0)=\($1)"}).joined(separator: "&")
        let url = "\(app.scheme):requestPay?\(parameterKeyValues)"
        return URL(string: url)!
    }
}
