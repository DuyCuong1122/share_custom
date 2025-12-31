import 'package:equatable/equatable.dart';

class ShareContent extends Equatable {
  final String text;
  final String? subject;
  final String? phone;
  final String? email;

  const ShareContent({
    required this.text,
    this.subject,
    this.phone,
    this.email,
  });

  @override
  List<Object?> get props => [text, subject, phone, email];
}
