import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'fib_payments_platform_interface.dart';

/// An implementation of [FibPaymentsPlatform] that uses method channels.
class MethodChannelFibPayments extends FibPaymentsPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('fib_payments');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
