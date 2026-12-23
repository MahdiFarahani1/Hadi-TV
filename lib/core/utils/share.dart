import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareHelper {
  static void shareApp(BuildContext context) {
    final String appLink = Platform.isAndroid
        ? 'https://play.google.com/store/apps/details?id=com.dijlah.haditv'
        : 'https://apps.apple.com/us/app/hadi-tv/id1532652138';

    final box = context.findRenderObject() as RenderBox?;
    Share.share(
      appLink,
      subject: 'أدعوك للاطلاع على هذا التطبيق',
      sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
    );
  }

  static Future<void> shareContent({
    required String title,
    required String content,
  }) async {
    await SharePlus.instance.share(ShareParams(title: title, text: content));
  }
}
