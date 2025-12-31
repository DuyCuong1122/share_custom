import 'package:flutter/material.dart';
import '../../domain/enums/share_target.dart';

class ShareBottomSheet extends StatelessWidget {
  final void Function(ShareTarget target) onSelect;

  const ShareBottomSheet({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final items = [
      _ShareItem('WhatsApp', Icons.chat, ShareTarget.whatsapp),
      _ShareItem('Messenger', Icons.message, ShareTarget.messenger),
      _ShareItem('Facebook', Icons.facebook, ShareTarget.facebook),
      _ShareItem('Instagram', Icons.camera_alt, ShareTarget.instagram),
      _ShareItem('Twitter', Icons.alternate_email, ShareTarget.twitter),
      _ShareItem('Zalo', Icons.forum, ShareTarget.zalo),
      _ShareItem('SMS', Icons.sms, ShareTarget.sms),
      _ShareItem('Email', Icons.email, ShareTarget.email),
      _ShareItem('Copy', Icons.copy, ShareTarget.copy),
      _ShareItem('Tiktok', Icons.share, ShareTarget.tiktok),
    ];
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text('Chia sẻ qua'),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return GestureDetector(
                onTap: () => onSelect(item.target),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Icon(item.icon, size: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(item.label, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ShareItem {
  final String label;
  final IconData icon;
  final ShareTarget target;

  _ShareItem(this.label, this.icon, this.target);
}
