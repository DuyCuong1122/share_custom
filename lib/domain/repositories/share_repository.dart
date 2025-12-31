import '../entities/share_content.dart';
import '../enums/share_target.dart';

abstract class ShareRepository {
  Future<bool> share(ShareTarget target, ShareContent content);
}
