import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fortegatecollect/appcore/providers.dart/app_provider.dart';
import 'package:fortegatecollect/appcore/utils/constants.dart';
import 'package:fortegatecollect/screens/home/home_view.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../appcore/utils/pagetransitions.dart';

class SurveyWebView extends StatefulWidget {
  final dynamic token;

  final dynamic surveyid;

  const SurveyWebView({Key? key, required this.surveyid, required this.token})
    : super(key: key);
  @override
  State<SurveyWebView> createState() => _SurveyWebViewState();
}

class _SurveyWebViewState extends State<SurveyWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
   final String baseUrl = dotenv.env['LS_BASE_URL'] ?? '';

  final String url = '${baseUrl}survey/index&sid=${widget.surveyid}&token=${widget.token}&newtest=Y';  
  print(url);
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onNavigationRequest: (request) {
            if (request.url.startsWith('https://www.google.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    final userProviderValue = Provider.of<AppProvider?>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left_outlined),
              onPressed: () => {
                userProviderValue?.fetchSurveys(),

                //////fire a refresh function
                Navigator.pushReplacement(
                  context,
                  SlideTransition1(HomeView(pageId: 1)),
                ),

                //////fire a refresh function
                Navigator.pushReplacement(
                  context,
                  SlideTransition1(HomeView(pageId: 1)),
                ),
              },
            ),
            InkWell(
              onTap: () => {
                userProviderValue?.fetchSurveys(),

                //////fire a refresh function
                Navigator.pushReplacement(
                  context,
                  SlideTransition1(HomeView(pageId: 1)),
                ),
              },

              child: Text(
                context.tr('Back_to_Surveys'),
                style: TextStyle(fontSize: 14.sp, color: AppGreen),
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: Column(
                children: [
                  Expanded(child: SizedBox(height: double.infinity)),
                  CircularProgressIndicator(),
                  Text('Loading Survey...'),
                  Expanded(child: SizedBox(height: double.infinity)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
