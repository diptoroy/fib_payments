import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'fib_payments_method_channel.dart';

abstract class FibPaymentsPlatform extends PlatformInterface {
  /// Constructs a FibPaymentsPlatform.
  FibPaymentsPlatform() : super(token: _token);

  static final Object _token = Object();

  static FibPaymentsPlatform _instance = MethodChannelFibPayments();

  /// The default instance of [FibPaymentsPlatform] to use.
  ///
  /// Defaults to [MethodChannelFibPayments].
  static FibPaymentsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FibPaymentsPlatform] when
  /// they register themselves.
  static set instance(FibPaymentsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
