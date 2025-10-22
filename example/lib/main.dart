import 'package:flutter/material.dart';
import 'package:fib_payments/fib_payments.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app_links/app_links.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FIB Payments Example',
      home: PaymentDemoPage(),
    );
  }
}

class PaymentDemoPage extends StatefulWidget {
  @override
  _PaymentDemoPageState createState() => _PaymentDemoPageState();
}

class _PaymentDemoPageState extends State<PaymentDemoPage> {
  late FibPayments fibPayments;
  String? _lastPaymentId;
  String? _statusMessage;
  String? _personalAppLink;
  late AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    fibPayments = FibPayments(
      clientId: 'your-client-id',
      clientSecret: 'your-client-secret',
      environment: 'stage',
    );
    _appLinks = AppLinks();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _appLinks.uriLinkStream.listen((Uri uri) {
      print('Deep link received: $uri');
      
      // Check for payment completion redirect
      if (uri.scheme == 'sdk' && uri.host == 'fibNew.com') {
        print('Payment completed! Processing redirect...');
        setState(() {
          _statusMessage = 'Payment completed! Redirected back to app.';
        });
        // Check payment status
        if (_lastPaymentId != null) {
          _checkStatus();
        }
      }
    });
  }

  Future<void> _authenticateAndStartPayment() async {
    setState(() {
      _statusMessage = 'Authenticating...';
      _personalAppLink = null;
    });
    try {
      await fibPayments.authenticate();
      setState(() => _statusMessage = 'Authenticated! Starting payment...');
      await _startPayment();
    } catch (e) {
      setState(() => _statusMessage = 'Auth failed: $e');
    }
  }

  Future<void> _startPayment() async {
    setState(() {
      _statusMessage = 'Initiating payment...';
      _personalAppLink = null;
    });
    try {
      print('=== CREATING PAYMENT ===');
      print('Amount: 250');
      print('Description: Demo Order');
      print('Status Callback: https://your-callback.com');
      print('Redirect URI: fib_payments_example://payment_complete');
      
      final response = await fibPayments.createPayment(PaymentRequest(
        amount: '250',
        description: 'Demo Order',
        statusCallbackUrl: 'https://your-callback.com',
        redirectUri: 'sdk://fibNew.com/payment_complete',
      ));
      
      _lastPaymentId = response.paymentId;
      _personalAppLink = response.personalAppLink;
      
      // Log successful payment creation
      print('Payment created successfully: ${response.paymentId}');
      
      setState(() => _statusMessage = 'Payment started: ${response.paymentId}\nPersonal App Link: ${response.personalAppLink}');
    } catch (e) {
      print('Payment failed: $e');
      setState(() => _statusMessage = 'Payment failed: $e');
    }
  }

  Future<void> _checkStatus() async {
    if (_lastPaymentId == null) return;
    setState(() => _statusMessage = 'Checking payment status...');
    try {
      final status = await fibPayments.checkPaymentStatus(_lastPaymentId!);
      setState(() => _statusMessage = 'Payment status: ${status.status}');
    } catch (e) {
      setState(() => _statusMessage = 'Status check failed: $e');
    }
  }

  Future<void> _cancelPayment() async {
    if (_lastPaymentId == null) return;
    setState(() => _statusMessage = 'Canceling payment...');
    try {
      await fibPayments.cancelPayment(_lastPaymentId!);
      setState(() => _statusMessage = 'Payment canceled');
    } catch (e) {
      setState(() => _statusMessage = 'Cancel failed: $e');
    }
  }

  Future<void> _refundPayment() async {
    if (_lastPaymentId == null) return;
    setState(() => _statusMessage = 'Requesting refund...');
    try {
      await fibPayments.refundPayment(_lastPaymentId!);
      setState(() => _statusMessage = 'Refund requested');
    } catch (e) {
      setState(() => _statusMessage = 'Refund failed: $e');
    }
  }

  Future<void> _launchPersonalAppLink() async {
    if (_personalAppLink == null) {
      setState(() => _statusMessage = 'No personal app link available');
      return;
    }
    
    print('=== LAUNCHING PERSONAL APP LINK ===');
    print('Link: $_personalAppLink');
    
    try {
      final uri = Uri.parse(_personalAppLink!);
      print('Parsed URI: $uri');
      print('Scheme: ${uri.scheme}');
      print('Host: ${uri.host}');
      print('Path: ${uri.path}');
      print('Query: ${uri.query}');
      print('Fragment: ${uri.fragment}');
      
      // Try different launch modes
      final canLaunch = await canLaunchUrl(uri);
      print('Can launch URL: $canLaunch');
      
      if (canLaunch) {
        print('Attempting to launch with externalApplication mode...');
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          setState(() => _statusMessage = 'Launching FIB Personal App...');
          print('Launch successful with externalApplication!');
          return;
        } catch (e) {
          print('ExternalApplication failed: $e');
        }
        
        print('Trying with platformDefault mode...');
        try {
          await launchUrl(uri, mode: LaunchMode.platformDefault);
          setState(() => _statusMessage = 'Launching FIB Personal App...');
          print('Launch successful with platformDefault!');
          return;
        } catch (e) {
          print('PlatformDefault failed: $e');
        }
        
        print('Trying with inAppWebView mode...');
        try {
          await launchUrl(uri, mode: LaunchMode.inAppWebView);
          setState(() => _statusMessage = 'Launching FIB Personal App...');
          print('Launch successful with inAppWebView!');
          return;
        } catch (e) {
          print('InAppWebView failed: $e');
        }
        
        setState(() => _statusMessage = 'All launch modes failed for: $_personalAppLink');
      } else {
        print('Cannot launch URL - trying to open in browser instead...');
        // Try to open in browser as fallback
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          setState(() => _statusMessage = 'Opening in browser: $_personalAppLink');
        } catch (e) {
          setState(() => _statusMessage = 'Cannot launch: $_personalAppLink\nError: $e');
        }
      }
    } catch (e) {
      print('Launch error: $e');
      setState(() => _statusMessage = 'Launch failed: $e\nLink: $_personalAppLink');
    }
    print('===================================');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FIB Payments Example')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: _authenticateAndStartPayment,
              child: const Text('Authenticate & Start Payment'),
            ),
            ElevatedButton(
              onPressed: _lastPaymentId != null ? _checkStatus : null,
              child: const Text('Check Payment Status'),
            ),
            ElevatedButton(
              onPressed: _lastPaymentId != null ? _cancelPayment : null,
              child: const Text('Cancel Payment'),
            ),
            ElevatedButton(
              onPressed: _lastPaymentId != null ? _refundPayment : null,
              child: const Text('Refund Payment'),
            ),
            const SizedBox(height: 20),
            if (_statusMessage != null) Text(_statusMessage!),
            if (_lastPaymentId != null) ...[
              const SizedBox(height: 10),
              Text('Last Payment ID: $_lastPaymentId'),
            ],
            if (_personalAppLink != null)
              ElevatedButton(
                onPressed: _launchPersonalAppLink,
                child: const Text('Open FIB Personal App'),
              ),
          ],
        ),
      ),
    );
  }
}

