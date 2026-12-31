import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/strayspark_state.dart';

class BackupMenuButton extends StatelessWidget {
  const BackupMenuButton({super.key, required this.state});

  final StraySparkState state;

  @override
  Widget build(BuildContext context) {
    if (!state.canBackupRestore) {
      return const SizedBox.shrink();
    }
    return PopupMenuButton<String>(
      tooltip: 'Backup and restore',
      icon: const Icon(Icons.backup_outlined),
      onSelected: (action) {
        if (action == 'export') {
          _export(context);
        } else {
          _import(context);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'export', child: Text('Export JSON backup')),
        PopupMenuItem(value: 'import', child: Text('Restore JSON backup')),
      ],
    );
  }

  Future<void> _export(BuildContext context) async {
    try {
      final contents = await state.createJsonBackup();
      final date = DateTime.now().toIso8601String().substring(0, 10);
      final saved = await FilePicker.saveFile(
        fileName: 'strayspark-backup-$date.json',
        bytes: Uint8List.fromList(utf8.encode(contents)),
        mimeType: 'application/json',
        dialogTitle: 'Save StraySpark backup',
      );
      if (saved != null && context.mounted) {
        _showMessage(context, 'StraySpark JSON backup saved.');
      }
    } on Exception catch (error) {
      if (context.mounted) {
        _showMessage(context, 'Backup export failed: $error');
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    try {
      final selected = await FilePicker.pickFile(
        dialogTitle: 'Choose a StraySpark JSON backup',
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (selected == null || !context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Replace local data?'),
          content: const Text(
            'Restoring this backup replaces all current StraySpark records on '
            'this device. This cannot be undone. The file is validated and '
            'restored as one transaction.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Replace and restore'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      final contents = utf8.decode(await selected.readAsBytes());
      await state.restoreJsonBackup(contents);
      if (context.mounted) _showMessage(context, 'Backup restored.');
    } on FormatException catch (error) {
      if (context.mounted) {
        _showMessage(context, 'Backup file is invalid: $error');
      }
    } on StateError catch (error) {
      if (context.mounted) {
        _showMessage(context, 'Backup restore failed: ${error.message}');
      }
    } on Exception catch (error) {
      if (context.mounted) {
        _showMessage(context, 'Backup restore failed: $error');
      }
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
