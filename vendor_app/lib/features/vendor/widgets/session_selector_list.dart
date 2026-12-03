import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/session_model.dart';

/// Displays selectable daily sessions for a show with live seat statistics.
class SessionSelectorList extends StatelessWidget {
  const SessionSelectorList({
    super.key,
    required this.sessions,
    required this.onSessionSelected,
  });

  final List<SessionModel> sessions;
  final ValueChanged<SessionModel> onSessionSelected;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Text('No sessions configured for this show.'),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < sessions.length; i++) ...[
          _SessionTile(
            session: sessions[i],
            onTap: () => onSessionSelected(sessions[i]),
          ),
          if (i < sessions.length - 1) const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.onTap,
  });

  final SessionModel session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final booked = session.bookedCount;
    final total = session.totalSeats;
    final available = session.availableCount;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          session.timeLabel,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$booked / $total booked',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: session.occupancyRate,
                  minHeight: 8,
                  backgroundColor: AppColors.seatAvailableBackground,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    booked == total ? AppColors.error : AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$available seats available • Tap to inspect 47-seat map',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
