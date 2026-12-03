import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/seat_layout_config.dart';
import '../models/session_model.dart';
import '../repositories/show_repository.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/seat_layout_grid.dart';

/// Displays real-time 47-seat availability and exact booked positions
/// for a chosen session of a show.
class SeatManagementScreen extends StatefulWidget {
  const SeatManagementScreen({
    super.key,
    required this.showId,
    required this.showTitle,
    required this.initialSessionId,
    required this.showRepository,
  });

  final String showId;
  final String showTitle;
  final String initialSessionId;
  final ShowRepository showRepository;

  @override
  State<SeatManagementScreen> createState() => _SeatManagementScreenState();
}

class _SeatManagementScreenState extends State<SeatManagementScreen> {
  late String _selectedSessionId;
  final SeatLayoutConfig _layoutConfig = SeatLayoutConfig();

  @override
  void initState() {
    super.initState();
    _selectedSessionId = widget.initialSessionId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seat Management',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.showTitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<SessionModel>>(
        stream: widget.showRepository.watchSessions(widget.showId),
        builder: (context, sessionsSnapshot) {
          if (sessionsSnapshot.hasError) {
            return EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Unable to load sessions',
              message: sessionsSnapshot.error.toString(),
            );
          }
          if (!sessionsSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final sessions = sessionsSnapshot.data!;
          if (sessions.isEmpty) {
            return const EmptyStateView(
              icon: Icons.event_seat_outlined,
              title: 'No sessions found',
              message: 'This show currently has no scheduled sessions.',
            );
          }

          final activeSession = sessions.firstWhere(
            (s) => s.id == _selectedSessionId,
            orElse: () => sessions.first,
          );

          return StreamBuilder<SessionModel?>(
            stream: widget.showRepository.watchSession(
              showId: widget.showId,
              sessionId: activeSession.id,
            ),
            builder: (context, sessionSnapshot) {
              final session = sessionSnapshot.data ?? activeSession;
              final bookedNumbers = session.bookedSeatNumbers;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSessionSwitcher(sessions, session.id),
                        const SizedBox(height: AppSpacing.md),
                        _buildStatsRow(context, session),
                        const SizedBox(height: AppSpacing.md),
                        SeatLayoutGrid(
                          session: session,
                          layoutConfig: _layoutConfig,
                          onSeatTap: (position) {
                            final isBooked = session.isSeatBooked(
                              position.seatNumber,
                            );
                            final status = isBooked ? 'Booked' : 'Available';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Seat #${position.seatNumber} '
                                  '(${position.formatted}) • $status',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildBookedPositionsCard(context, bookedNumbers),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSessionSwitcher(
    List<SessionModel> sessions,
    String activeId,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final session in sessions) ...[
            ChoiceChip(
              label: Text('${session.timeLabel} (${session.bookedCount}/47)'),
              selected: session.id == activeId,
              onSelected: (_) {
                setState(() => _selectedSessionId = session.id);
              },
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, SessionModel session) {
    return Row(
      children: [
        Expanded(
          child: _StatPill(
            label: 'Booked',
            value: '${session.bookedCount}',
            color: AppColors.seatBookedText,
            background: AppColors.seatBookedBackground,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatPill(
            label: 'Available',
            value: '${session.availableCount}',
            color: AppColors.seatAvailableText,
            background: AppColors.seatAvailableBackground,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatPill(
            label: 'Total Capacity',
            value: '${session.totalSeats}',
            color: AppColors.primary,
            background: AppColors.primary.withValues(alpha: 0.08),
          ),
        ),
      ],
    );
  }

  Widget _buildBookedPositionsCard(
    BuildContext context,
    List<int> bookedNumbers,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booked Seat Positions (${bookedNumbers.length})',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (bookedNumbers.isEmpty)
              Text(
                'No seats have been booked for this session yet.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final seatNumber in bookedNumbers)
                    Chip(
                      avatar: const Icon(
                        Icons.event_seat_rounded,
                        size: 16,
                        color: AppColors.seatBookedText,
                      ),
                      backgroundColor: AppColors.seatBookedBackground,
                      side: const BorderSide(
                        color: AppColors.seatBookedBorder,
                      ),
                      label: Text(
                        'Seat #$seatNumber '
                        '(${_layoutConfig.positionOf(seatNumber).formatted})',
                        style: const TextStyle(
                          color: AppColors.seatBookedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
