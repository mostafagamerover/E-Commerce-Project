import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/seat_layout_config.dart';
import '../models/session_model.dart';

/// Visual 47-seat arena map driven dynamically by [SeatLayoutConfig].
class SeatLayoutGrid extends StatelessWidget {
  SeatLayoutGrid({
    super.key,
    required this.session,
    SeatLayoutConfig? layoutConfig,
    this.onSeatTap,
  }) : layoutConfig = layoutConfig ?? SeatLayoutConfig();

  final SessionModel session;
  final SeatLayoutConfig layoutConfig;
  final ValueChanged<SeatPosition>? onSeatTap;

  @override
  Widget build(BuildContext context) {
    final rows = layoutConfig.buildSeatRows();
    final maxColumns = layoutConfig.rowSizes.reduce(math.max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ArenaStageBanner(),
            const SizedBox(height: AppSpacing.md),
            const _SeatLegend(),
            const SizedBox(height: AppSpacing.md),
            LayoutBuilder(
              builder: (context, constraints) {
                const rowLabelWidth = 28.0;
                const horizontalGap = 6.0;
                final availableWidth =
                    constraints.maxWidth - rowLabelWidth - AppSpacing.sm;
                final rawSeatWidth =
                    (availableWidth - (maxColumns - 1) * horizontalGap) /
                    maxColumns;
                final seatSize = rawSeatWidth.clamp(28.0, 44.0);

                return Column(
                  children: [
                    for (var r = 0; r < rows.length; r++) ...[
                      Row(
                        children: [
                          SizedBox(
                            width: rowLabelWidth,
                            child: Text(
                              'R${r + 1}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: horizontalGap,
                                children: [
                                  for (final seatNumber in rows[r])
                                    _SeatTile(
                                      seatNumber: seatNumber,
                                      size: seatSize,
                                      isBooked: session.isSeatBooked(
                                        seatNumber,
                                      ),
                                      onTap: onSeatTap == null
                                          ? null
                                          : () => onSeatTap!(
                                              layoutConfig.positionOf(
                                                seatNumber,
                                              ),
                                            ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (r < rows.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ArenaStageBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.sports_soccer_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            'ARENA / FIELD SIDE',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _SeatLegend extends StatelessWidget {
  const _SeatLegend();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        _LegendItem(
          label: 'Available',
          background: AppColors.seatAvailableBackground,
          border: AppColors.seatAvailableBorder,
        ),
        SizedBox(width: AppSpacing.lg),
        _LegendItem(
          label: 'Booked',
          background: AppColors.seatBookedBackground,
          border: AppColors.seatBookedBorder,
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.background,
    required this.border,
  });

  final String label;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({
    required this.seatNumber,
    required this.size,
    required this.isBooked,
    this.onTap,
  });

  final int seatNumber;
  final double size;
  final bool isBooked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final background = isBooked
        ? AppColors.seatBookedBackground
        : AppColors.seatAvailableBackground;
    final border = isBooked
        ? AppColors.seatBookedBorder
        : AppColors.seatAvailableBorder;
    final textColor = isBooked
        ? AppColors.seatBookedText
        : AppColors.seatAvailableText;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(AppSpacing.seatRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.seatRadius),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.seatRadius),
            border: Border.all(color: border, width: isBooked ? 1.6 : 1.1),
          ),
          child: Text(
            '$seatNumber',
            style: TextStyle(
              fontSize: size < 34 ? 11 : 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
