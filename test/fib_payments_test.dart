import 'package:flutter_test/flutter_test.dart';
import 'package:fib_payments/fib_payments.dart';
import 'package:fib_payments/fib_payments_platform_interface.dart';
import 'package:fib_payments/fib_payments_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFibPaymentsPlatform
    with MockPlatformInterfaceMixin
    implements FibPaymentsPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final FibPaymentsPlatform initialPlatform = FibPaymentsPlatform.instance;

  test('$MethodChannelFibPayments is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFibPayments>());
  });

  test('getPlatformVersion', () async {
    FibPayments fibPaymentsPlugin = FibPayments();
    MockFibPaymentsPlatform fakePlatform = MockFibPaymentsPlatform();
    FibPaymentsPlatform.instance = fakePlatform;

    expect(await fibPaymentsPlugin.getPlatformVersion(), '42');
  });
}
