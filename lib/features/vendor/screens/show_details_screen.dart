import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_theme.dart';
import '../models/session_model.dart';
import '../models/show_model.dart';
import '../repositories/show_repository.dart';
import '../widgets/delete_show_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/session_selector_list.dart';
import '../widgets/show_image_view.dart';
import 'seat_management_screen.dart';

/// Displays detailed information for a show and lets the vendor pick a session.
class ShowDetailsScreen extends StatelessWidget {
  const ShowDetailsScreen({
    super.key,
    required this.showId,
    required this.showRepository,
  });

  final String showId;
  final ShowRepository showRepository;

  void _openSeatManagement(
    BuildContext context,
    ShowModel show,
    SessionModel session,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SeatManagementScreen(
          showId: show.id,
          showTitle: show.title,
          initialSessionId: session.id,
          showRepository: showRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ShowModel?>(
      stream: showRepository.watchShowById(showId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Show Details')),
            body: EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Error loading show',
              message: snapshot.error.toString(),
            ),
          );
        }

        if (!snapshot.hasData &&
            snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Show Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final show = snapshot.data;
        if (show == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Show Details')),
            body: const EmptyStateView(
              icon: Icons.event_busy_rounded,
              title: 'Show not found',
              message: 'This show may have been deleted.',
            ),
          );
        }

        final dateLabel = DateFormat('EEEE, MMM d, yyyy').format(show.showDate);

        return Scaffold(
          appBar: AppBar(
            title: Text(show.title),
            actions: [
              IconButton(
                tooltip: 'Delete Show',
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                ),
                onPressed: () async {
                  final deleted = await confirmAndDeleteShow(
                    context: context,
                    repository: showRepository,
                    show: show,
                  );
                  if (deleted && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ShowImageView(
                      imageUrlOrPath: show.imageUrl,
                      height: 210,
                      width: double.infinity,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.cardRadius,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              show.title,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  dateLabel,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              show.description,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.45,
                                  ),
                            ),
                            const Divider(height: AppSpacing.lg),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _SummaryStat(
                                  label: 'Sessions',
                                  value: '${show.sessionCount}',
                                ),
                                _SummaryStat(
                                  label: 'Total Booked',
                                  value: '${show.totalBookedSeats}',
                                ),
                                _SummaryStat(
                                  label: 'Total Capacity',
                                  value: '${show.totalCapacity}',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Select a Session to Manage Seats',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SessionSelectorList(
                      sessions: show.sessions,
                      onSessionSelected: (session) =>
                          _openSeatManagement(context, show, session),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
