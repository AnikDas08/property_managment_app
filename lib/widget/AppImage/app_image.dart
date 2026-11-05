import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../constant/app_api_url.dart';
import '../../constant/const_color.dart';
import '../../utils/profile_initials.dart';
import '../AppLoader/app_loader.dart';
import '../text/custom_text.dart';

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.color = Colors.grey,
    this.fit = BoxFit.fill,
    this.height,
    this.path,
    this.url,
    this.width,
    this.filePath,
    this.iconColor,
    this.name,
  });

  final String? path;
  final String? filePath;
  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color color;
  final Color? iconColor;

  /// When set, empty/broken images show name initials (for profile photos).
  final String? name;

  @override
  Widget build(BuildContext context) {
    return _buildImage();
  }

  Widget _fallback() => _PlaceholderWidget(
        width: width,
        height: height,
        name: name,
      );

  Widget _buildImage() {
    if (filePath != null) {
      if (filePath!.isEmpty || filePath!.toLowerCase().contains('null')) {
        return _fallback();
      }
      try {
        final localFile = File(filePath!);
        if (localFile.existsSync()) {
          return Image.file(
            localFile,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => _fallback(),
          );
        }
      } catch (_) {}

      return _NetworkImage(
        imageUrl: filePath!,
        width: width,
        height: height,
        fit: fit,
        name: name,
      );
    }

    if (url != null) {
      if (url!.isEmpty || url!.toLowerCase().contains('null')) {
        return _fallback();
      }
      if (!url!.startsWith('http://') && !url!.startsWith('https://')) {
        try {
          final localFile = File(url!);
          if (localFile.existsSync()) {
            return Image.file(
              localFile,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, _, _) => _fallback(),
            );
          }
        } catch (_) {}
      }
      return _NetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: fit,
        name: name,
      );
    }

    if (path != null) {
      if (path!.isEmpty || path!.toLowerCase().contains('null')) {
        return _fallback();
      }

      final isRemote = path!.startsWith('http://') ||
          path!.startsWith('https://') ||
          path!.startsWith('/uploads');
      final isAsset = path!.startsWith('assets/');

      if (!isRemote && !isAsset) {
        try {
          final localFile = File(path!);
          if (localFile.existsSync()) {
            return Image.file(
              localFile,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, _, _) => _fallback(),
            );
          }
        } catch (_) {}
      }

      if (isRemote) {
        return _NetworkImage(
          imageUrl: path!,
          width: width,
          height: height,
          fit: fit,
          name: name,
        );
      }

      return Image.asset(
        path!,
        width: width,
        height: height,
        fit: fit,
        color: iconColor,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    return _fallback();
  }
}

class _NetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? name;

  const _NetworkImage({
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.name,
  });

  @override
  Widget build(BuildContext context) {
    final String resolvedUrl = AppApiUrl.resolveImageUrl(imageUrl);

    return CachedNetworkImage(
      imageUrl: resolvedUrl,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholderFadeInDuration: Duration.zero,
      useOldImageOnUrlChange: true,
      filterQuality: FilterQuality.low,
      placeholder: (context, url) =>
          _LoadingWidget(width: width, height: height),
      errorWidget: (context, url, error) => _PlaceholderWidget(
        width: width,
        height: height,
        name: name,
      ),
    );
  }
}

class _LoadingWidget extends StatelessWidget {
  final double? width;
  final double? height;

  const _LoadingWidget({this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade100,
      child: Center(child: AppLoader(size: 30.sp)),
    );
  }
}

class _PlaceholderWidget extends StatelessWidget {
  final double? width;
  final double? height;
  final String? name;

  const _PlaceholderWidget({this.width, this.height, this.name});

  @override
  Widget build(BuildContext context) {
    final hasName = name != null && name!.trim().isNotEmpty;
    if (hasName) {
      final initials = ProfileInitials.fromName(name);
      final bg = ProfileInitials.colorFromName(name);
      final side = width ?? height ?? 40;
      return Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        color: bg.withAlpha(28),
        child: CustomText(
          title: initials,
          textSize: (side * 0.36).clamp(10, 28).toDouble().sp,
          fontWeight: FontWeight.w700,
          textColor: bg,
          textAlign: TextAlign.center,
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      color: ConstColor.primaryColor.withAlpha(20),
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: ((width ?? height ?? 40) * 0.5).clamp(16, 40),
          color: ConstColor.primaryColor.withAlpha(160),
        ),
      ),
    );
  }
}

class CustomHttpClient extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
