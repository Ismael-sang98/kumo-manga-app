import 'package:flutter/material.dart';
import 'package:manga_app/services/anilist_oauth.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AnilistLoginScreen extends StatefulWidget {
  final String clientId;
  final String state;

  const AnilistLoginScreen({
    super.key,
    required this.clientId,
    required this.state,
  });

  @override
  State<AnilistLoginScreen> createState() => _AnilistLoginScreenState();
}

class _AnilistLoginScreenState extends State<AnilistLoginScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    final authUrl = buildAnilistAuthorizationUri(
      clientId: widget.clientId,
      state: widget.state,
    );

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onPageFinished: (String url) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
            });
            _detectRouteError();
          },
          onWebResourceError: (error) {
            if (!mounted || error.isForMainFrame == false) return;
            setState(() {
              _isLoading = false;
              _errorMessage = 'Impossible de charger la page AniList.';
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;

            if (isAnilistCallback(uri)) {
              _handleRedirect(uri);
              return NavigationDecision.prevent;
            }

            final isAniList =
                uri.scheme == 'https' &&
                (uri.host == 'anilist.co' || uri.host.endsWith('.anilist.co'));
            return isAniList
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(authUrl);
  }

  void _handleRedirect(Uri uri) {
    final result = parseAnilistCallback(uri, expectedState: widget.state);
    if (mounted) Navigator.pop(context, result);
  }

  Future<void> _detectRouteError() async {
    try {
      final body = await _controller.runJavaScriptReturningResult(
        'document.body ? document.body.innerText : ""',
      );
      if (!mounted) return;
      final text = body.toString();
      if (text.contains('API route not found')) {
        setState(() {
          _errorMessage =
              'La Redirect URL de votre client AniList est incorrecte. '
              'Configurez-la exactement sur $anilistRedirectUrl, puis réessayez.';
        });
      } else if (text.contains('unsupported_grant_type')) {
        setState(() {
          _errorMessage =
              'AniList a refusé le type de connexion. Fermez cette page, '
              'vérifiez que la Redirect URL est exactement '
              '$anilistRedirectUrl, puis relancez la connexion.';
        });
      }
    } catch (_) {
      // Certaines pages refusent l’inspection JavaScript. La navigation continue.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion AniList'), centerTitle: true),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
