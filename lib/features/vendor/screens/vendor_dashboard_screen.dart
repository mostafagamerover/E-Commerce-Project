import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../models/show_model.dart';
import '../repositories/show_repository.dart';
import '../services/image_picker_service.dart';
import '../widgets/dashboard_summary_card.dart';
import '../widgets/delete_show_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/show_card.dart';
import 'add_show_screen.dart';
import 'show_details_screen.dart';
import 'show_list_screen.dart';

/// Main entry screen for the Vendor App displaying show & booking summaries.
class VendorDashboardScreen extends StatelessWidget {
  const VendorDashboardScreen({
    super.key,
    required this.showRepository,
    required this.imagePickerService,
  });

  final ShowRepository showRepository;
  final ImagePickerService imagePickerService;

  void _openAddShow(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddShowScreen(
          showRepository: showRepository,
          imagePickerService: imagePickerService,
        ),
      ),
    );
  }

  void _openShowList(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowListScreen(
          showRepository: showRepository,
          imagePickerService: imagePickerService,
        ),
      ),
    );
  }

  void _openShowDetails(BuildContext context, ShowModel show) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowDetailsScreen(
          showId: show.id,
          showRepository: showRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appTitle,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Show & Seat Management',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _openShowList(context),
            tooltip: 'All Shows',
            icon: const Icon(Icons.view_list_rounded),
          ),
        ],
      ),
      body: StreamBuilder<List<ShowModel>>(
        stream: showRepository.watchShows(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Unable to load dashboard',
              message: snapshot.error.toString(),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final shows = snapshot.data!;
          final totalShows = shows.length;
          final totalSessions = shows.fold<int>(
            0,
            (sum, s) => sum + s.sessionCount,
          );
          final totalCapacity = shows.fold<int>(
            0,
            (sum, s) => sum + s.totalCapacity,
          );
          final totalBooked = shows.fold<int>(
            0,
            (sum, s) => sum + s.totalBookedSeats,
          );
          final occupancyPct = totalCapacity == 0
              ? 0
              : ((totalBooked / totalCapacity) * 100).round();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSummaryGrid(
                      context: context,
                      totalShows: totalShows,
                      totalSessions: totalSessions,
                      totalBooked: totalBooked,
                      totalCapacity: totalCapacity,
                      occupancyPct: occupancyPct,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _QuickActionsBar(
                      onAddShow: () => _openAddShow(context),
                      onViewAllShows: () => _openShowList(context),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Upcoming Shows',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        if (shows.isNotEmpty)
                          TextButton(
                            onPressed: () => _openShowList(context),
                            child: const Text('See All'),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (shows.isEmpty)
                      EmptyStateView(
                        icon: Icons.stadium_outlined,
                        title: 'No shows scheduled yet',
                        message:
                            'Create your first arena show with up to '
                            '${AppConstants.maxSessionsPerDay} daily sessions.',
                        actionLabel: 'Create First Show',
                        onAction: () => _openAddShow(context),
                      )
                    else
                      Column(
                        children: [
                          for (final show in shows.take(4)) ...[
                            ShowCard(
                              show: show,
                              onTap: () => _openShowDetails(context, show),
                              onDelete: () => confirmAndDeleteShow(
                                context: context,
                                repository: showRepository,
                                show: show,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddShow(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Show'),
      ),
    );
  }

  Widget _buildSummaryGrid({
    required BuildContext context,
    required int totalShows,
    required int totalSessions,
    required int totalBooked,
    required int totalCapacity,
    required int occupancyPct,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 680 ? 4 : 2;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppSpacing.sm,
          mainAxisSpacing: AppSpacing.sm,
          childAspectRatio: constraints.maxWidth >= 680 ? 1.25 : 1.32,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            DashboardSummaryCard(
              label: 'Total Shows',
              value: '$totalShows',
              icon: Icons.stadium_rounded,
              subtitle: 'Active listings',
            ),
            DashboardSummaryCard(
              label: 'Daily Sessions',
              value: '$totalSessions',
              icon: Icons.schedule_rounded,
              subtitle: 'Max ${AppConstants.maxSessionsPerDay} / show',
              accentColor: AppColors.primaryLight,
            ),
            DashboardSummaryCard(
              label: 'Booked Seats',
              value: '$totalBooked',
              icon: Icons.event_seat_rounded,
              subtitle: 'Of $totalCapacity seats',
              accentColor: AppColors.accent,
            ),
            DashboardSummaryCard(
              label: 'Occupancy',
              value: '$occupancyPct%',
              icon: Icons.bar_chart_rounded,
              subtitle: '${AppConstants.totalSeatsPerSession} seats / session',
              accentColor: AppColors.warning,
            ),
          ],
        );
      },
    );
  }
}

class _QuickActionsBar extends StatelessWidget {
  const _QuickActionsBar({
    required this.onAddShow,
    required this.onViewAllShows,
  });

  final VoidCallback onAddShow;
  final VoidCallback onViewAllShows;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onAddShow,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('New Show'),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onViewAllShows,
            icon: const Icon(Icons.list_alt_rounded),
            label: const Text('All Shows'),
          ),
        ),
      ],
    );
  }
}
