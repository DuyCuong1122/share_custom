import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'presentation/widgets/share_bottom_sheet.dart';
import 'presentation/share/share_cubit.dart';
import 'domain/usecases/share_to_target_usecase.dart';
import 'data/repositories/share_repository_impl.dart';
import 'data/datasources/platform_share_channel.dart';
import 'domain/entities/share_content.dart';
import 'domain/enums/share_target.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Share App',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: BlocProvider(
        create: (_) => ShareCubit(ShareToTargetUseCase(ShareRepositoryImpl(PlatformShareChannel()))),
        child: const ShareHomePage(),
      ),
    );
  }
}

class ShareHomePage extends StatelessWidget {
  const ShareHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShareCubit>();
    final content = const ShareContent(
      text: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/SubaruOutbackOnStreetAndDirt.mp4',
      subject: 'Giới thiệu ứng dụng',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Chia sẻ')),
      body: BlocListener<ShareCubit, ShareState>(
        listener: (context, state) {
          if (state.status == ShareStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã mở ứng dụng chia sẻ')));
            cubit.reset();
          } else if (state.status == ShareStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error ?? 'Có lỗi xảy ra')));
            cubit.reset();
          }
        },
        child: Center(
          child: ElevatedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: false,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                builder: (_) => ShareBottomSheet(
                  onSelect: (target) {
                    Navigator.of(context).pop();
                    cubit.share(target, content);
                  },
                ),
              );
            },
            child: const Text('Mở chia sẻ'),
          ),
        ),
      ),
    );
  }
}
