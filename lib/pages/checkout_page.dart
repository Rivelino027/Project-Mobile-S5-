import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

// Conditional import for WebView
import 'checkout_webview.dart'
    if (dart.library.html) 'checkout_webview_stub.dart';

class CheckoutPage extends StatefulWidget {
  final String invoiceUrl;
  final String orderId;

  const CheckoutPage({
    super.key,
    required this.invoiceUrl,
    required this.orderId,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _isLoading = false;
  bool _paymentLaunched = false;

  @override
  void initState() {
    super.initState();
    // For platforms that don't support WebView, launch external browser
    if (!_isWebViewSupported()) {
      _launchPaymentInBrowser();
    }
  }

  bool _isWebViewSupported() {
    // WebView is only supported on Android and iOS
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> _launchPaymentInBrowser() async {
    setState(() => _isLoading = true);

    final uri = Uri.parse(widget.invoiceUrl);

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );

      if (launched) {
        setState(() {
          _isLoading = false;
          _paymentLaunched = true;
        });
      } else {
        setState(() => _isLoading = false);
        _showCopyUrlDialog();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showCopyUrlDialog();
    }
  }

  void _showCopyUrlDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Buka Manual'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Copy link ini dan buka di browser:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(
                widget.invoiceUrl,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: widget.invoiceUrl));
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Link copied!')),
              );
              setState(() => _paymentLaunched = true);
            },
            child: const Text('Copy Link'),
          ),
        ],
      ),
    );
  }

  void _copyUrl() {
    Clipboard.setData(ClipboardData(text: widget.invoiceUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Link pembayaran disalin!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // If WebView is supported, use it
    if (_isWebViewSupported()) {
      return CheckoutWebView(
        invoiceUrl: widget.invoiceUrl,
        orderId: widget.orderId,
      );
    }

    // Otherwise show a simple page with button to open browser
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _paymentLaunched ? Icons.open_in_browser : Icons.payment,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 24),
              Text(
                _paymentLaunched
                    ? 'Halaman pembayaran telah dibuka'
                    : 'Pembayaran Order',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.orderId,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              if (_paymentLaunched) ...[
                const Text(
                  'Selesaikan pembayaran di browser, lalu kembali ke aplikasi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _copyUrl,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Link'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Selesai'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                _isLoading
                    ? const CircularProgressIndicator()
                    : Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _launchPaymentInBrowser,
                            icon: const Icon(Icons.open_in_browser),
                            label: const Text('Buka Halaman Pembayaran'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: _copyUrl,
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Copy Link Manual'),
                          ),
                        ],
                      ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
