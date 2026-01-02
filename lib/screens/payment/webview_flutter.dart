import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class PaymentWebView extends StatefulWidget {
  final String url;
  final String returnUrl;

  const PaymentWebView({
    Key? key,
    required this.url,
    required this.returnUrl,
  }) : super(key: key);

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // ✅ Enable WebView debugging
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final WebViewController controller = 
        WebViewController.fromPlatformCreationParams(params);

    // ✅ Android specific settings
    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() => _isLoading = true);
            print('[WebView] Loading: $url');
            
            // Check for return URL
            if (url.contains('vnpay-return') || url.contains(widget.returnUrl)) {
              print('[WebView] Payment callback detected');
              Navigator.of(context).pop({'success': true, 'url': url});
            }
          },
          onPageFinished: (String url) {
            setState(() => _isLoading = false);
            print('[WebView] Finished: $url');
          },
          onWebResourceError: (WebResourceError error) {
            print('[WebView Error] Description: ${error.description}');
            print('[WebView Error] Code: ${error.errorCode}');
            print('[WebView Error] Type: ${error.errorType}');
            
            // Show error to user
            if (mounted) {
              _showErrorDialog(error.description);
            }
          },
          onHttpError: (HttpResponseError error) {
            print('[WebView HTTP Error] ${error.response?.statusCode}');
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));

    _controller = controller;
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Lỗi kết nối'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Không thể kết nối đến trang thanh toán:'),
            SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
            SizedBox(height: 16),
            Text('Vui lòng kiểm tra:'),
            Text('• Kết nối internet'),
            Text('• VPN/Proxy'),
            Text('• DNS settings'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Close webview
            },
            child: Text('Đóng'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Retry loading
              _controller.loadRequest(Uri.parse(widget.url));
            },
            child: Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Thanh toán VNPay'),
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () => _showCancelDialog(),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang tải trang thanh toán...'),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hủy thanh toán?'),
        content: Text('Bạn có chắc muốn hủy giao dịch này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Không'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, {'cancelled': true});
            },
            child: Text('Hủy', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}