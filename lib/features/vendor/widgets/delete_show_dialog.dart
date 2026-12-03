import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/show_model.dart';
import '../repositories/show_repository.dart';

/// Shared delete confirmation flow used across Vendor screens.
Future<bool> confirmAndDeleteShow({
  required BuildContext context,
  required ShowRepository repository,
  required ShowModel show,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete Show'),
      content: Text(
        'Are you sure you want to delete "${show.title}" and all '
        '${show.sessionCount} of its sessions?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            minimumSize: const Size(88, 40),
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;

  try {
    await repository.deleteShow(show.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "${show.title}".')),
      );
    }
    return true;
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete show: $error')),
      );
    }
    return false;
  }
}
