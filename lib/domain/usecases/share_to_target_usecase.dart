import '../entities/share_content.dart';
import '../enums/share_target.dart';
import '../repositories/share_repository.dart';

class ShareToTargetUseCase {
  final ShareRepository repository;

  ShareToTargetUseCase(this.repository);

  Future<bool> call(ShareTarget target, ShareContent content) {
    return repository.share(target, content);
  }
}
