import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../AppImage/app_image.dart';
import '../text/custom_text.dart';

class FullScreenImageViewer {
  static bool isNetworkPath(String path) {
    return path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('/uploads') ||
        path.startsWith('/') ||
        path.startsWith('uploads/');
  }

  static void show(
    String photoUrl, {
    String title = 'Photo',
    List<String>? gallery,
    int initialIndex = 0,
  }) {
    if (photoUrl.isEmpty) return;

    final images = (gallery != null && gallery.isNotEmpty)
        ? gallery.where((e) => e.isNotEmpty).toList()
        : [photoUrl];
    if (images.isEmpty) return;

    var start = initialIndex;
    if (start < 0 || start >= images.length) {
      start = images.indexOf(photoUrl);
      if (start < 0) start = 0;
    }

    Get.dialog(
      _FullScreenImageDialog(
        images: images,
        initialIndex: start,
        title: title,
      ),
      barrierColor: Colors.black.withAlpha(240),
    );
  }
}

class _FullScreenImageDialog extends StatefulWidget {
  const _FullScreenImageDialog({
    required this.images,
    required this.initialIndex,
    required this.title,
  });

  final List<String> images;
  final int initialIndex;
  final String title;

  @override
  State<_FullScreenImageDialog> createState() => _FullScreenImageDialogState();
}

class _FullScreenImageDialogState extends State<_FullScreenImageDialog> {
  late final PageController _pageController;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final multi = widget.images.length > 1;
    final title = multi
        ? '${widget.title} (${_index + 1}/${widget.images.length})'
        : widget.title;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: CustomText(
          title: title,
          textSize: 16.sp,
          fontWeight: FontWeight.w700,
          textColor: Colors.white,
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) {
          final path = widget.images[i];
          final isNetwork = FullScreenImageViewer.isNetworkPath(path);
          return Center(
            child: InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4.0,
              child: AppImage(
                url: isNetwork ? path : null,
                filePath: isNetwork ? null : path,
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}
