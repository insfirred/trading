import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class RenameDeleteResult {
  final bool deleted;
  final String? newName;

  RenameDeleteResult.rename(this.newName) : deleted = false;
  RenameDeleteResult.delete()
      : deleted = true,
        newName = null;
}

class RenameDeleteDialog extends StatefulWidget {
  final String currentName;
  final List<String> existingNames;
  static const int maxNameLength = 24;

  const RenameDeleteDialog({
    super.key,
    required this.currentName,
    required this.existingNames,
  });

  @override
  State<RenameDeleteDialog> createState() => _RenameDeleteDialogState();
}

class _RenameDeleteDialogState extends State<RenameDeleteDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _validate() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      _error = 'Name cannot be empty';
    } else if (name != widget.currentName &&
        widget.existingNames.contains(name)) {
      _error = 'Name must be unique';
    } else {
      _error = null;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final charCount = _controller.text.length;
    final canSave = _error == null && _controller.text.trim().isNotEmpty;

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rename watchlist',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: RenameDeleteDialog.maxNameLength,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                counterText: '',
                errorText: _error,
              ),
              onChanged: (_) => _validate(),
            ),
            const SizedBox(height: 8),
            Text(
              '$charCount / ${RenameDeleteDialog.maxNameLength} characters · names must be unique',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      minimumSize: const Size(0, 41),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: canSave
                        ? () => Navigator.pop(
                              context,
                              RenameDeleteResult.rename(
                                  _controller.text.trim()),
                            )
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue,
                      foregroundColor: AppColors.textPrimary,
                      minimumSize: const Size(0, 41),
                    ),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.border),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => Navigator.pop(context, RenameDeleteResult.delete()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Delete watchlist',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.red,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Removes the list and stops its price subscriptions. Holdings are not affected.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
