part of 'share_cubit.dart';

enum ShareStatus { idle, sending, success, failure }

class ShareState extends Equatable {
  final ShareStatus status;
  final String? error;

  const ShareState({this.status = ShareStatus.idle, this.error});

  ShareState copyWith({ShareStatus? status, String? error}) {
    return ShareState(status: status ?? this.status, error: error);
  }

  @override
  List<Object?> get props => [status, error];
}
