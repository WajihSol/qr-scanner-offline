import 'package:flutter/material.dart';
import '../../core/models/scan_record.dart';
import '../../core/models/scan_type.dart';
import '../../core/repositories/scan_repository.dart';
import '../common/widgets/empty_state.dart';
import '../result/result_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    required this.scanRepository,
    super.key,
  });

  final ScanRepository scanRepository;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late Future<List<ScanRecord>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = widget.scanRepository.getHistory();
  }

  Future<void> _refresh() async {
    setState(() {
      _historyFuture = widget.scanRepository.getHistory();
    });
  }

  Future<void> _deleteItem(ScanRecord item) async {
    final id = item.id;
    if (id == null) {
      return;
    }
    await widget.scanRepository.deleteScanById(id);
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    await _refresh();
    messenger.showSnackBar(
      const SnackBar(content: Text('Scan deleted')),
    );
  }

  Future<void> _clearAllWithConfirmation() async {
    final navigator = Navigator.of(context);
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear all history?'),
          content: const Text('This will remove all saved scans.'),
          actions: [
            TextButton(
              onPressed: () => navigator.pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => navigator.pop(true),
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) {
      return;
    }

    await widget.scanRepository.clearHistory();
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    await _refresh();
    messenger.showSnackBar(
      const SnackBar(content: Text('History cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            onPressed: _clearAllWithConfirmation,
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear all',
          ),
        ],
      ),
      body: FutureBuilder<List<ScanRecord>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const EmptyState(
              title: 'Unable to load history',
              message: 'Please try again.',
              icon: Icons.error_outline,
            );
          }

          final items = snapshot.data ?? <ScanRecord>[];
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: [
                  const SizedBox(height: 120),
                  EmptyState(
                    title: 'No scan history',
                    message: 'Scanned results will appear here.',
                    icon: Icons.history,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (context, index) {
                final item = items[index];
                final dismissKey = ValueKey<int>(item.id ?? index);

                return Dismissible(
                  key: dismissKey,
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  confirmDismiss: (_) async {
                    final navigator = Navigator.of(context);
                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Delete scan?'),
                          content:
                              const Text('This scan will be removed locally.'),
                          actions: [
                            TextButton(
                              onPressed: () => navigator.pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => navigator.pop(true),
                              child: const Text('Delete'),
                            ),
                          ],
                        );
                      },
                    );
                    return shouldDelete == true;
                  },
                  onDismissed: (_) => _deleteItem(item),
                  child: ListTile(
                    title: Text(
                      item.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${item.type.label}  ${item.scannedAt.toLocal()}',
                    ),
                    leading: const Icon(Icons.qr_code_2),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ResultPage(
                            content: item.content,
                            saveToHistoryOnOpen: false,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
