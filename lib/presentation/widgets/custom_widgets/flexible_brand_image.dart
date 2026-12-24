import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: depend_on_referenced_packages
import 'dart:ui_web' as ui_web;

enum _ImageKind { raster, svg, tiff, unknown }

/// Brand/logo image for admin web.
/// - Normal formats: [CachedNetworkImage]
/// - SVG: flutter_svg
/// - TIFF: browser `<img>` on web (Chrome can show it), convert elsewhere
class FlexibleBrandImage extends StatelessWidget {
  final String? url;
  final List<int>? bytes;
  final String? fileName;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  const FlexibleBrandImage({
    super.key,
    this.url,
    this.bytes,
    this.fileName,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final hasBytes = bytes != null && bytes!.isNotEmpty;
    final networkUrl = url?.trim();
    final hasUrl = networkUrl != null && networkUrl.isNotEmpty;

    if (!hasBytes && !hasUrl) {
      return errorWidget ?? _defaultError();
    }

    final kind = _detectKind(
      fileName: fileName,
      url: networkUrl,
      bytes: hasBytes ? bytes : null,
    );
    final error = errorWidget ?? _defaultError();

    if (hasBytes) {
      final data = Uint8List.fromList(bytes!);
      switch (kind) {
        case _ImageKind.svg:
          return SvgPicture.memory(
            data,
            fit: fit,
            width: width,
            height: height,
            placeholderBuilder: (_) => placeholder ?? _defaultLoading(),
          );
        case _ImageKind.tiff:
          return _TiffImage(
            bytes: data,
            fit: fit,
            width: width,
            height: height,
            placeholder: placeholder,
            errorWidget: error,
          );
        case _ImageKind.raster:
        case _ImageKind.unknown:
          return Image.memory(
            data,
            fit: fit,
            width: width,
            height: height,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => error,
          );
      }
    }

    switch (kind) {
      case _ImageKind.svg:
        return SvgPicture.network(
          networkUrl!,
          fit: fit,
          width: width,
          height: height,
          placeholderBuilder: (_) => placeholder ?? _defaultLoading(),
        );
      case _ImageKind.tiff:
        // Chrome can render TIFF via HTML <img>; Flutter codec cannot.
        if (kIsWeb) {
          return _WebHtmlNetworkImage(
            url: networkUrl!,
            fit: fit,
            width: width,
            height: height,
            errorWidget: error,
          );
        }
        return _TiffImage(
          url: networkUrl,
          fit: fit,
          width: width,
          height: height,
          placeholder: placeholder,
          errorWidget: error,
        );
      case _ImageKind.raster:
      case _ImageKind.unknown:
        return CachedNetworkImage(
          imageUrl: networkUrl!,
          fit: fit,
          width: width,
          height: height,
          placeholder: (_, __) => placeholder ?? _defaultLoading(),
          errorWidget: (_, __, ___) => error,
        );
    }
  }

  static _ImageKind _detectKind({
    String? fileName,
    String? url,
    List<int>? bytes,
  }) {
    final name = (fileName ?? _nameFromUrl(url) ?? '').toLowerCase();

    if (name.endsWith('.svg') || (bytes != null && _looksLikeSvg(bytes))) {
      return _ImageKind.svg;
    }
    if (name.endsWith('.tiff') ||
        name.endsWith('.tif') ||
        (bytes != null && _looksLikeTiff(bytes))) {
      return _ImageKind.tiff;
    }
    if (name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.webp') ||
        name.endsWith('.gif') ||
        name.endsWith('.bmp')) {
      return _ImageKind.raster;
    }
    if (bytes != null && _looksLikeRaster(bytes)) {
      return _ImageKind.raster;
    }
    return _ImageKind.unknown;
  }

  static String? _nameFromUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    try {
      final segments = Uri.parse(url).pathSegments;
      if (segments.isEmpty) return null;
      return segments.last;
    } catch (_) {
      return null;
    }
  }

  static bool _looksLikeSvg(List<int> bytes) {
    if (bytes.isEmpty) return false;
    final header = String.fromCharCodes(
      bytes.take(bytes.length < 120 ? bytes.length : 120),
    ).trimLeft().toLowerCase();
    return header.startsWith('<svg') ||
        header.startsWith('<?xml') ||
        header.startsWith('<!doctype svg');
  }

  static bool _looksLikeTiff(List<int> bytes) {
    if (bytes.length < 4) return false;
    return (bytes[0] == 0x49 &&
            bytes[1] == 0x49 &&
            bytes[2] == 0x2A &&
            bytes[3] == 0x00) ||
        (bytes[0] == 0x4D &&
            bytes[1] == 0x4D &&
            bytes[2] == 0x00 &&
            bytes[3] == 0x2A);
  }

  static bool _looksLikeRaster(List<int> bytes) {
    if (bytes.length < 4) return false;
    if (bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return true;
    }
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return true;
    }
    if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) {
      return true;
    }
    return false;
  }

  static Widget _defaultLoading() {
    return const Center(
      child: SizedBox(
        width: 14,
        height: 14,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  static Widget _defaultError() {
    return const ColoredBox(
      color: Color(0xFFF5F5F5),
      child: Center(child: Icon(Icons.broken_image_outlined, size: 18)),
    );
  }
}

final Set<String> _registeredHtmlImageViews = <String>{};

class _WebHtmlNetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget errorWidget;

  const _WebHtmlNetworkImage({
    required this.url,
    required this.fit,
    this.width,
    this.height,
    required this.errorWidget,
  });

  String get _viewType => 'brand-html-img-${url.hashCode}';

  @override
  Widget build(BuildContext context) {
    if (!_registeredHtmlImageViews.contains(_viewType)) {
      // ignore: undefined_prefixed_name
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
        final image = html.ImageElement()
          ..src = url
          ..style.width = '100%'
          ..style.height = '100%'
          ..style.objectFit = _cssObjectFit(fit)
          ..style.border = '0'
          ..draggable = false;
        return image;
      });
      _registeredHtmlImageViews.add(_viewType);
    }

    return SizedBox(
      width: width,
      height: height,
      child: HtmlElementView(viewType: _viewType),
    );
  }

  static String _cssObjectFit(BoxFit fit) {
    switch (fit) {
      case BoxFit.contain:
        return 'contain';
      case BoxFit.fill:
        return 'fill';
      case BoxFit.fitWidth:
      case BoxFit.fitHeight:
      case BoxFit.scaleDown:
        return 'scale-down';
      case BoxFit.none:
        return 'none';
      case BoxFit.cover:
        return 'cover';
    }
  }
}

class _TiffImage extends StatefulWidget {
  final String? url;
  final Uint8List? bytes;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget errorWidget;

  const _TiffImage({
    this.url,
    this.bytes,
    required this.fit,
    this.width,
    this.height,
    this.placeholder,
    required this.errorWidget,
  });

  @override
  State<_TiffImage> createState() => _TiffImageState();
}

class _TiffImageState extends State<_TiffImage> {
  Uint8List? _pngBytes;
  bool _loading = true;
  bool _failed = false;
  Object? _token;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _TiffImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        !_bytesEqual(oldWidget.bytes, widget.bytes)) {
      _load();
    }
  }

  Future<void> _load() async {
    final token = Object();
    _token = token;

    setState(() {
      _loading = true;
      _failed = false;
      _pngBytes = null;
    });

    try {
      Uint8List source;
      if (widget.bytes != null && widget.bytes!.isNotEmpty) {
        source = widget.bytes!;
      } else {
        final url = widget.url?.trim();
        if (url == null || url.isEmpty) {
          throw StateError('No TIFF source');
        }
        final response = await http.get(Uri.parse(url));
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw StateError('TIFF download failed');
        }
        source = response.bodyBytes;
      }

      final png = await compute(_convertTiffToPng, source);
      if (!mounted || _token != token) return;

      if (png == null) {
        setState(() {
          _loading = false;
          _failed = true;
        });
        return;
      }

      setState(() {
        _pngBytes = png;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || _token != token) return;
      setState(() {
        _loading = false;
        _failed = true;
        _pngBytes = null;
      });
    }
  }

  static bool _bytesEqual(Uint8List? a, Uint8List? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return widget.placeholder ?? FlexibleBrandImage._defaultLoading();
    }
    if (_failed || _pngBytes == null) {
      return widget.errorWidget;
    }
    return Image.memory(
      _pngBytes!,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => widget.errorWidget,
    );
  }
}

Uint8List? _convertTiffToPng(Uint8List source) {
  try {
    final decoded = img.decodeImage(source);
    if (decoded == null) return null;

    final preview = decoded.width > 160 || decoded.height > 160
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? 160 : null,
            height: decoded.height > decoded.width ? 160 : null,
          )
        : decoded;

    return Uint8List.fromList(img.encodePng(preview));
  } catch (_) {
    return null;
  }
}
