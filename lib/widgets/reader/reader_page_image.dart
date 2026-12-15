import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:manga_app/widgets/reader/reader_page_placeholder.dart';
import 'package:manga_app/widgets/shared/image_motion.dart';

/// Page réseau du lecteur, réessayable, avec emplacement au ratio d'une page.
class ReaderPageImage extends StatefulWidget {
  const ReaderPageImage({
    super.key,
    required this.imageUrl,
    required this.pageNumber,
    required this.fit,
    this.httpHeaders,
    this.localPath,
    this.onNetworkError,
  });

  final String imageUrl;
  final int pageNumber;
  final Map<String, String>? httpHeaders;
  final BoxFit fit;
  final String? localPath;
  final VoidCallback? onNetworkError;

  @override
  State<ReaderPageImage> createState() => _ReaderPageImageState();
}

class _ReaderPageImageState extends State<ReaderPageImage> {
  int _retryKey = 0;
  bool _notifiedError = false;

  @override
  void didUpdateWidget(covariant ReaderPageImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _notifiedError = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      fadeInDuration: kImageFadeIn,
      fadeOutDuration: kImageFadeOut,
      key: ValueKey('${widget.imageUrl}_$_retryKey'),
      imageUrl: widget.imageUrl,
      httpHeaders: widget.httpHeaders,
      fit: widget.fit,
      width: double.infinity,
      placeholder: (context, url) =>
          ReaderPagePlaceholder(pageNumber: widget.pageNumber),
      errorWidget: (context, url, error) {
        if (!_notifiedError && widget.onNetworkError != null) {
          _notifiedError = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onNetworkError?.call();
          });
        }
        return ReaderPageError(
          message: widget.localPath == null
              ? 'Page non téléchargée et réseau indisponible.'
              : 'La page locale est illisible.',
          onRetry: () => setState(() => _retryKey++),
        );
      },
    );
  }
}
