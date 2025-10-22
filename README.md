# FIB Payments Flutter Plugin

A Flutter plugin for integrating FIB (First Iraqi Bank) payment SDK. This plugin provides a simple and secure way to handle payments through FIB's payment system with support for payment creation, status checking, cancellation, and refunds.

## Features

- ✅ **Payment Creation** - Create payments with customizable amounts and descriptions
- ✅ **Payment Status Checking** - Real-time payment status monitoring
- ✅ **Payment Cancellation** - Cancel pending payments
- ✅ **Payment Refunds** - Process refunds for completed transactions
- ✅ **Deep Link Integration** - Seamless redirect handling after payment completion
- ✅ **Multi-Environment Support** - Development, staging, and production environments
- ✅ **Cross-Platform** - Works on both Android and iOS

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  fib_payments: ^1.0.0
```

Then run:

```bash
flutter pub get
```

## Setup

### Android Configuration

Add the following to your `android/app/src/main/AndroidManifest.xml` to handle payment redirects:

```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTop">
    <!-- ... existing intent filters ... -->
    
    <!-- Deep link intent filter for payment redirects -->
    <intent-filter android:autoVerify="true">
        <action android:name="android.intent.action.VIEW" />
        <category android:name="android.intent.category.DEFAULT" />
        <category android:name="android.intent.category.BROWSABLE" />
        <data android:scheme="sdk" android:host="fibNew.com" />
    </intent-filter>
</activity>
```

### iOS Configuration

For iOS, add the following to your `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>fib_payments</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>sdk</string>
        </array>
    </dict>
</array>
```

## Usage

### Basic Setup

```dart
import 'package:fib_payments/fib_payments.dart';

// Initialize the FIB Payments service
final fibPayments = FibPayments(
  clientId: 'your-client-id',
  clientSecret: 'your-client-secret',
  environment: 'stage', // 'dev', 'stage', or 'prod'
);
```

### Creating a Payment

```dart
try {
  // Authenticate first
  await fibPayments.authenticate();
  
  // Create a payment
  final response = await fibPayments.createPayment(PaymentRequest(
    amount: '100.00',
    description: 'Order #12345',
    statusCallbackUrl: 'https://your-app.com/callback',
    redirectUri: 'sdk://fibNew.com/payment_complete',
  ));
  
  print('Payment ID: ${response.paymentId}');
  print('Personal App Link: ${response.personalAppLink}');
  
} catch (e) {
  print('Payment failed: $e');
}
```

### Checking Payment Status

```dart
try {
  final status = await fibPayments.checkPaymentStatus('payment-id');
  print('Payment Status: ${status.status}');
} catch (e) {
  print('Status check failed: $e');
}
```

### Canceling a Payment

```dart
try {
  await fibPayments.cancelPayment('payment-id');
  print('Payment canceled successfully');
} catch (e) {
  print('Cancel failed: $e');
}
```

### Processing a Refund

```dart
try {
  await fibPayments.refundPayment('payment-id');
  print('Refund processed successfully');
} catch (e) {
  print('Refund failed: $e');
}
```

### Deep Link Handling

To handle payment completion redirects, set up deep link listening in your app:

```dart
import 'package:app_links/app_links.dart';

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _appLinks.uriLinkStream.listen((Uri uri) {
      if (uri.scheme == 'sdk' && uri.host == 'fibNew.com') {
        // Payment completed! Handle the redirect
        print('Payment completed: $uri');
        // Check payment status or update UI
      }
    });
  }
}
```

## API Reference

### FibPayments

Main class for handling FIB payments.

#### Constructor

```dart
FibPayments({
  required String clientId,
  required String clientSecret,
  required String environment,
})
```

#### Methods

- `Future<void> authenticate()` - Authenticate with FIB API
- `Future<PaymentResponse> createPayment(PaymentRequest request)` - Create a new payment
- `Future<PaymentStatus> checkPaymentStatus(String paymentId)` - Check payment status
- `Future<void> cancelPayment(String paymentId)` - Cancel a payment
- `Future<void> refundPayment(String paymentId)` - Process a refund

### PaymentRequest

Request model for creating payments.

```dart
PaymentRequest({
  required String amount,
  required String description,
  required String statusCallbackUrl,
  String? redirectUri,
  String? expiresIn,
  String? refundableFor,
})
```

### PaymentResponse

Response model containing payment details and app links.

```dart
PaymentResponse({
  required String paymentId,
  required String qrCode,
  required String readableCode,
  required String personalAppLink,
  required String businessAppLink,
  required String corporateAppLink,
  required String validUntil,
})
```

### PaymentStatus

Model for payment status information.

```dart
PaymentStatus({
  required String paymentId,
  required String status,
})
```

## Error Handling

The plugin provides custom exceptions for better error handling:

```dart
try {
  await fibPayments.createPayment(request);
} on FibAuthException catch (e) {
  print('Authentication failed: ${e.message}');
} on FibApiException catch (e) {
  print('API error: ${e.message}');
} catch (e) {
  print('Unexpected error: $e');
}
```

## Environment Configuration

The plugin supports three environments:

- **dev** - Development environment
- **stage** - Staging environment  
- **prod** - Production environment

## Example App

Check out the `example/` directory for a complete working example that demonstrates all features of the plugin.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.

## Support

For support, please open an issue on [GitHub](https://github.com/diptoroy/fib_payments/issues).

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a list of changes and version history.