import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/cache/app_image_cache.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_colors.dart';

/// Image locale ou réseau — affiche depuis le cache disque si déjà téléchargée.
class LocalImage extends StatefulWidget {
  const LocalImage({
    super.key,
    required this.imageUrl,
    required this.fallbackColor,
    required this.fallbackIcon,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.memCacheWidth,
    this.memCacheHeight,
    this.iconSize,
  });

  final String imageUrl;
  final Color fallbackColor;
  final IconData fallbackIcon;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final double? iconSize;

  @override
  State<LocalImage> createState() => _LocalImageState();
}

class _LocalImageState extends State<LocalImage> {
  File? _diskFile;
  bool _diskChecked = false;

  @override
  void initState() {
    super.initState();
    _loadDiskCache();
  }

  @override
  void didUpdateWidget(covariant LocalImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _diskFile = null;
      _diskChecked = false;
      _loadDiskCache();
    }
  }

  Future<void> _loadDiskCache() async {
    final resolved = AppConfig.resolveImageUrl(widget.imageUrl);
    if (resolved.isEmpty || AppConfig.isAssetPath(resolved)) {
      if (mounted) setState(() => _diskChecked = true);
      return;
    }

    final file = await AppImageCache.cachedFile(resolved);
    if (!mounted) return;
    setState(() {
      _diskFile = file;
      _diskChecked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final resolved = AppConfig.resolveImageUrl(widget.imageUrl);
    final size = widget.width ?? widget.height ?? 48.0;
    final fallback = _FallbackBox(
      color: widget.fallbackColor,
      icon: widget.fallbackIcon,
      iconSize: widget.iconSize ?? size * 0.4,
    );

    Widget child;
    if (resolved.isEmpty) {
      child = fallback;
    } else if (AppConfig.isAssetPath(resolved)) {
      child = Image.asset(
        resolved,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        cacheWidth: widget.memCacheWidth,
        cacheHeight: widget.memCacheHeight,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (_diskFile != null) {
      child = Image.file(
        _diskFile!,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        cacheWidth: widget.memCacheWidth,
        cacheHeight: widget.memCacheHeight,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (!_diskChecked) {
      child = fallback;
    } else {
      final cacheKey = AppImageCache.cacheKeyFor(resolved);
      child = CachedNetworkImage(
        imageUrl: resolved,
        cacheKey: cacheKey,
        cacheManager: AppImageCache.instance,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        memCacheWidth: widget.memCacheWidth,
        memCacheHeight: widget.memCacheHeight,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
        imageBuilder: (context, imageProvider) {
          // Après le premier téléchargement, basculer sur le fichier local.
          if (_diskFile == null) {
            AppImageCache.cachedFile(resolved).then((file) {
              if (file != null && mounted && _diskFile == null) {
                setState(() => _diskFile = file);
              }
            });
          }
          return Image(
            image: imageProvider,
            fit: widget.fit,
            width: widget.width,
            height: widget.height,
          );
        },
      );
    }

    if (widget.borderRadius != null) {
      child = ClipRRect(borderRadius: widget.borderRadius!, child: child);
    }

    if (widget.width != null || widget.height != null) {
      child = SizedBox(width: widget.width, height: widget.height, child: child);
    }

    return child;
  }
}

/// Avatar circulaire — assets locaux ou réseau (cache disque prioritaire).
class LocalAvatar extends StatefulWidget {
  const LocalAvatar({
    super.key,
    required this.imageUrl,
    required this.radius,
    this.fallbackColor = AppColors.lightGreen,
    this.fallbackIcon = Icons.person,
    this.iconColor = AppColors.primaryGreen,
  });

  final String imageUrl;
  final double radius;
  final Color fallbackColor;
  final IconData fallbackIcon;
  final Color iconColor;

  @override
  State<LocalAvatar> createState() => _LocalAvatarState();
}

class _LocalAvatarState extends State<LocalAvatar> {
  File? _diskFile;
  bool _diskChecked = false;

  @override
  void initState() {
    super.initState();
    _loadDiskCache();
  }

  @override
  void didUpdateWidget(covariant LocalAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _diskFile = null;
      _diskChecked = false;
      _loadDiskCache();
    }
  }

  Future<void> _loadDiskCache() async {
    final resolved = AppConfig.resolveImageUrl(widget.imageUrl);
    if (resolved.isEmpty || AppConfig.isAssetPath(resolved)) {
      if (mounted) setState(() => _diskChecked = true);
      return;
    }

    final file = await AppImageCache.cachedFile(resolved);
    if (!mounted) return;
    setState(() {
      _diskFile = file;
      _diskChecked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final resolved = AppConfig.resolveImageUrl(widget.imageUrl);
    if (resolved.isEmpty) {
      return CircleAvatar(
        radius: widget.radius,
        backgroundColor: widget.fallbackColor,
        child: Icon(
          widget.fallbackIcon,
          color: widget.iconColor,
          size: widget.radius * 0.9,
        ),
      );
    }

    if (AppConfig.isAssetPath(resolved)) {
      return CircleAvatar(
        radius: widget.radius,
        backgroundColor: widget.fallbackColor,
        backgroundImage: AssetImage(resolved),
      );
    }

    if (_diskFile != null) {
      return CircleAvatar(
        radius: widget.radius,
        backgroundColor: widget.fallbackColor,
        backgroundImage: FileImage(_diskFile!),
      );
    }

    if (!_diskChecked) {
      return CircleAvatar(
        radius: widget.radius,
        backgroundColor: widget.fallbackColor,
        child: Icon(
          widget.fallbackIcon,
          color: widget.iconColor,
          size: widget.radius * 0.9,
        ),
      );
    }

    final cacheKey = AppImageCache.cacheKeyFor(resolved);
    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.fallbackColor,
      backgroundImage: CachedNetworkImageProvider(
        resolved,
        cacheKey: cacheKey,
        cacheManager: AppImageCache.instance,
      ),
    );
  }
}

class _FallbackBox extends StatelessWidget {
  const _FallbackBox({
    required this.color,
    required this.icon,
    required this.iconSize,
  });

  final Color color;
  final IconData icon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Center(
        child: Icon(
          icon,
          color: AppColors.white.withValues(alpha: 0.88),
          size: iconSize,
        ),
      ),
    );
  }
}
