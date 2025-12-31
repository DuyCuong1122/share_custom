import 'package:flutter/services.dart';
import '../../domain/entities/share_content.dart';
import '../../domain/enums/share_target.dart';
import '../../domain/repositories/share_repository.dart';
import '../datasources/platform_share_channel.dart';

class ShareRepositoryImpl implements ShareRepository {
  final PlatformShareChannel _channel;

  ShareRepositoryImpl(this._channel);

  @override
  Future<bool> share(ShareTarget target, ShareContent content) async {
    if (target == ShareTarget.copy) {
      await Clipboard.setData(ClipboardData(text: content.text));
      return true;
    }
    return _channel.share(target, content);
  }
}
