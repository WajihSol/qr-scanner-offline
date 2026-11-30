import 'package:flutter/material.dart';

class PrivacyNoticePage extends StatelessWidget {
  const PrivacyNoticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Notice')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _NoticeCard(
            title: 'Offline App',
            message: 'This app works offline.',
          ),
          SizedBox(height: 12),
          _NoticeCard(
            title: 'Data Stays Here',
            message: 'Scans and settings stay on your device.',
          ),
          SizedBox(height: 12),
          _NoticeCard(
            title: 'No Data Sent',
            message: 'No scan data is sent to servers or cloud services.',
          ),
          SizedBox(height: 12),
          _NoticeCard(
            title: 'History Is Optional',
            message: 'You can turn history off and clear it anytime.',
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
      ),
    );
  }
}
