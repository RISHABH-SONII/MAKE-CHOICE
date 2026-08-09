import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:make_choice/utils/appColors.dart';

const String _videoUrl = "https://www.youtube.com/watch?v=0KLFCdx2rIY";

class PersonalizeVideo extends StatefulWidget {
  const PersonalizeVideo({super.key});

  @override
  State<PersonalizeVideo> createState() => _PersonalizeVideoState();
}

class _PersonalizeVideoState extends State<PersonalizeVideo> {
  late final WebViewController _webViewController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(_videoUrl));
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: double.infinity,
        height: 250,
        child: Stack(
          children: [
            WebViewWidget(controller: _webViewController),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: AppColors.PrimaryColor,
                  strokeWidth: 2.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}