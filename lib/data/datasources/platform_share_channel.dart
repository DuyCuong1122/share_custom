import 'package:flutter/services.dart';
import '../../domain/entities/share_content.dart';
import '../../domain/enums/share_target.dart';

class PlatformShareChannel {
  static const _channel = MethodChannel('custom_share');

  Future<bool> share(ShareTarget target, ShareContent content) async {
    final targetName = _mapTarget(target);
    final args = {
      'target': targetName,
      'text': content.text,
      'subject': content.subject,
      'phone': content.phone,
      'email': content.email,
    }..removeWhere((key, value) => value == null);
    final res = await _channel.invokeMethod('share', args);
    return res == true;
  }

  String _mapTarget(ShareTarget target) {
    switch (target) {
      case ShareTarget.whatsapp:
        return 'whatsapp';
      case ShareTarget.messenger:
        return 'messenger';
      case ShareTarget.facebook:
        return 'facebook';
      case ShareTarget.instagram:
        return 'instagram';
      case ShareTarget.twitter:
        return 'twitter';
      case ShareTarget.zalo:
        return 'zalo';
      case ShareTarget.sms:
        return 'sms';
      case ShareTarget.email:
        return 'email';
      case ShareTarget.tiktok:
        return 'tiktok';
      case ShareTarget.copy:
        return 'copy';
    }
  }
}
