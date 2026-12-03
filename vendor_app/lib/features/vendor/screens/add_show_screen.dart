import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../models/session_model.dart';
import '../repositories/show_repository.dart';
import '../services/image_picker_service.dart';
import '../widgets/show_image_view.dart';

/// Form screen allowing the vendor to create a new show with up to 5 sessions.
class AddShowScreen extends StatefulWidget {
  const AddShowScreen({
    super.key,
    required this.showRepository,
    required this.imagePickerService,
  });

  final ShowRepository showRepository;
  final ImagePickerService imagePickerService;

  @override
  State<AddShowScreen> createState() => _AddShowScreenState();
}

class _AddShowScreenState extends State<AddShowScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedImagePath;
  final List<SessionDraft> _sessions = [];

  bool _isSaving = false;
  bool _isPickingImage = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ShowImageSource source) async {
    if (_isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final path = await widget.imagePickerService.pickImage(source);
      if (mounted && path != null) {
        setState(() => _selectedImagePath = path);
      }
    } on ImageSelectionException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Failed to pick image: $error');
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _pickShowDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickCustomSessionTime() async {
    if (_sessions.length >= AppConstants.maxSessionsPerDay) {
      _showMessage(
        'Maximum ${AppConstants.maxSessionsPerDay} sessions allowed per day.',
      );
      return;
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 18, minute: 0),
    );
    if (picked == null) return;

    final minutes = picked.hour * 60 + picked.minute;
    final label = SessionModel.formatTimeLabel(picked.hour, picked.minute);
    _addSessionDraft(SessionDraft(timeLabel: label, slotMinutes: minutes));
  }

  void _togglePreset(String timeLabel) {
    final minutes = SessionModel.tryParseTimeLabelToMinutes(timeLabel);
    if (minutes == null) return;

    final existingIndex = _sessions.indexWhere(
      (s) => s.slotMinutes == minutes,
    );
    if (existingIndex != -1) {
      setState(() => _sessions.removeAt(existingIndex));
      return;
    }

    _addSessionDraft(SessionDraft(timeLabel: timeLabel, slotMinutes: minutes));
  }

  void _addSessionDraft(SessionDraft draft) {
    if (_sessions.length >= AppConstants.maxSessionsPerDay) {
      _showMessage(
        'Maximum ${AppConstants.maxSessionsPerDay} sessions allowed per day.',
      );
      return;
    }
    if (_sessions.any((s) => s.slotMinutes == draft.slotMinutes)) {
      _showMessage('${draft.timeLabel} is already added.');
      return;
    }
    setState(() {
      _sessions.add(draft);
      _sessions.sort((a, b) => a.slotMinutes.compareTo(b.slotMinutes));
    });
  }

  Future<void> _saveShow() async {
    if (_isSaving) return;
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) return;

    if (_sessions.isEmpty) {
      _showMessage('Please select at least 1 daily session time.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.showRepository.createShow(
        title: _titleController.text,
        description: _descriptionController.text,
        showDate: _selectedDate,
        sessions: _sessions,
        localImagePath: _selectedImagePath,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Show created successfully.')),
      );
    } catch (error) {
      _showMessage('Could not save show: $error');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('EEE, MMM d, yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Add New Show')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImageSection(),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Show Title',
                      hintText: 'e.g. Champions Derby Night',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a show title.';
                      }
                      if (value.trim().length < 3) {
                        return 'Title must be at least 3 characters.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Describe the match or arena show...',
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a description.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildDateSelector(formattedDate),
                  const SizedBox(height: AppSpacing.md),
                  _buildSessionManager(),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : _saveShow,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(_isSaving ? 'Saving Show...' : 'Create Show'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Show Cover Image',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_selectedImagePath != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _selectedImagePath = null),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Remove'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ShowImageView(
              imageUrlOrPath: _selectedImagePath ?? '',
              height: 170,
              width: double.infinity,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isPickingImage
                        ? null
                        : () => _pickImage(ShowImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isPickingImage
                        ? null
                        : () => _pickImage(ShowImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(String formattedDate) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: _pickShowDate,
        leading: const Icon(
          Icons.calendar_month_rounded,
          color: AppColors.primary,
        ),
        title: const Text('Show Date'),
        subtitle: Text(formattedDate),
        trailing: const Text(
          'Change',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSessionManager() {
    final count = _sessions.length;
    final atLimit = count >= AppConstants.maxSessionsPerDay;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Daily Sessions ($count/${AppConstants.maxSessionsPerDay})',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${AppConstants.totalSeatsPerSession} seats / session',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.seatAvailableText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tap quick time slots or add a custom time (max '
              '${AppConstants.maxSessionsPerDay} per day).',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final preset in AppConstants.defaultSessionTimePresets)
                  FilterChip(
                    label: Text(preset),
                    selected: _sessions.any((s) => s.timeLabel == preset),
                    onSelected: (_) => _togglePreset(preset),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: atLimit ? null : _pickCustomSessionTime,
              icon: const Icon(Icons.add_alarm_rounded),
              label: Text(
                atLimit
                    ? 'Maximum ${AppConstants.maxSessionsPerDay} sessions reached'
                    : 'Add Custom Time Slot',
              ),
            ),
            if (_sessions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                'Selected Sessions (sorted):',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final session in _sessions)
                    InputChip(
                      label: Text(session.timeLabel),
                      onDeleted: () => setState(
                        () => _sessions.removeWhere(
                          (s) => s.slotMinutes == session.slotMinutes,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
