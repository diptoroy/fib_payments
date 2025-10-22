import Flutter
import UIKit

public class FibPaymentsPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "fib_payments", binaryMessenger: registrar.messenger())
    let instance = FibPaymentsPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    // TODO: Integrate FIBPaymentSDK methods here
    result(FlutterError(code: "unimplemented", message: "Not implemented on iOS", details: nil))
  }
}
