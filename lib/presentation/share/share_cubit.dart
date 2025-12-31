import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/share_content.dart';
import '../../domain/enums/share_target.dart';
import '../../domain/usecases/share_to_target_usecase.dart';

part 'share_state.dart';

class ShareCubit extends Cubit<ShareState> {
  final ShareToTargetUseCase useCase;

  ShareCubit(this.useCase) : super(const ShareState());

  Future<void> share(ShareTarget target, ShareContent content) async {
    emit(state.copyWith(status: ShareStatus.sending));
    try {
      final ok = await useCase(target, content);
      if (ok) {
        emit(state.copyWith(status: ShareStatus.success));
      } else {
        emit(state.copyWith(status: ShareStatus.failure, error: 'Không thể chia sẻ')); 
      }
    } catch (e) {
      emit(state.copyWith(status: ShareStatus.failure, error: e.toString()));
    }
  }

  void reset() {
    emit(const ShareState());
  }
}
