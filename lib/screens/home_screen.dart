import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

import '../utils/constants.dart';
import '../widgets/no_internet_widget.dart';
import '../widgets/loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  bool _canGoBack = false;
  String _currentUrl = AppConstants.homeUrl;
  String _pageTitle = AppConstants.appName;
  StreamSubscription? _connectivitySubscription;
  
  @override
  void initState() {
    super.initState();
    _initWebView();
    _listenToConnectivity();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('url')) {
        _loadUrl(args['url']);
      }
    });
  }
  
  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppConstants.backgroundColor)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
              _hasError = false;
              _currentUrl = url;
            });
          },
          onPageFinished: (url) async {
            setState(() {
              _isLoading = false;
            });
            
            final title = await _controller.getTitle();
            setState(() {
              _pageTitle = title ?? AppConstants.appName;
            });
            
            final canGoBack = await _controller.canGoBack();
            setState(() {
              _canGoBack = canGoBack;
            });
          },
          onWebResourceError: (error) {
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          },
          onNavigationRequest: (request) {
            return _handleNavigationRequest(request);
          },
        ),
      )
      ..loadRequest(Uri.parse(AppConstants.homeUrl));
  }
  
  void _listenToConnectivity() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none && _hasError) {
        _reload();
      }
    });
  }
  
  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    final url = request.url;
    
    // Si c'est une URL externe (WhatsApp, Facebook, tel:, mailto:) -> ouvrir dans navigateur
    if (AppConstants.isExternalUrl(url)) {
      _launchExternalUrl(url);
      return NavigationDecision.prevent;
    }
    
    // Sinon, TOUJOURS naviguer dans la WebView
    return NavigationDecision.navigate;
  }
  
  Future<void> _launchExternalUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
  
  void _loadUrl(String url) {
    _controller.loadRequest(Uri.parse(url));
  }
  
  void _reload() {
    setState(() {
      _hasError = false;
      _isLoading = true;
    });
    _controller.reload();
  }
  
  void _goBack() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
    }
  }
  
  void _goHome() {
    _controller.loadRequest(Uri.parse(AppConstants.homeUrl));
  }
  
  void _shareContent([String? content]) {
    final shareText = content ?? '${AppConstants.shareMessage}$_currentUrl';
    Share.share(shareText, subject: _pageTitle);
  }
  
  void _showMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.refresh, color: AppConstants.primaryColor),
              title: const Text('Actualiser'),
              onTap: () {
                Navigator.pop(context);
                _reload();
              },
            ),
            ListTile(
              leading: const Icon(Icons.home, color: AppConstants.primaryColor),
              title: const Text('Accueil'),
              onTap: () {
                Navigator.pop(context);
                _goHome();
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: AppConstants.accentColor),
              title: const Text('Partager'),
              onTap: () {
                Navigator.pop(context);
                _shareContent();
              },
            ),
            ListTile(
              leading: const Icon(Icons.open_in_browser, color: AppConstants.primaryColor),
              title: const Text('Ouvrir dans le navigateur'),
              onTap: () {
                Navigator.pop(context);
                _launchExternalUrl(_currentUrl);
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
  
  Future<bool> _onWillPop() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
      return false;
    }
    
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Quitter l\'application ?'),
        content: const Text('Voulez-vous vraiment fermer Bilokos Tek ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppConstants.accentColor),
            child: const Text('Oui'),
          ),
        ],
      ),
    );
    
    return shouldExit ?? false;
  }
  
  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              if (_isLoading)
                LinearProgressIndicator(
                  backgroundColor: AppConstants.backgroundColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.accentColor),
                ),
              Expanded(
                child: _hasError
                    ? NoInternetWidget(onRetry: _reload)
                    : Stack(
                        children: [
                          WebViewWidget(controller: _controller),
                          if (_isLoading) const LoadingWidget(),
                        ],
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: _canGoBack ? AppConstants.primaryColor : Colors.grey[400],
                    ),
                    onPressed: _canGoBack ? _goBack : null,
                    tooltip: 'Retour',
                  ),
                  IconButton(
                    icon: const Icon(Icons.home, color: AppConstants.primaryColor),
                    onPressed: _goHome,
                    tooltip: 'Accueil',
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: AppConstants.primaryColor),
                    onPressed: _reload,
                    tooltip: 'Actualiser',
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: AppConstants.accentColor),
                    onPressed: _shareContent,
                    tooltip: 'Partager',
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: AppConstants.primaryColor),
                    onPressed: _showMenu,
                    tooltip: 'Plus',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}