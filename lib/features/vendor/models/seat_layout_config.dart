import '../../../core/constants/app_constants.dart';

/// Represents the exact row and column position of a seat in the arena.
class SeatPosition {
  const SeatPosition({
    required this.seatNumber,
    required this.rowNumber,
    required this.columnNumber,
  });

  final int seatNumber;

  /// 1-based row index (1..rowCount).
  final int rowNumber;

  /// 1-based seat position within its row.
  final int columnNumber;

  String get formatted => 'Row $rowNumber, Seat $columnNumber';
}

/// Flexible configuration for arranging the 47 seats across rows.
///
/// Defaults to 5 rows of 8 seats + 1 row of 7 seats = 47 seats.
class SeatLayoutConfig {
  SeatLayoutConfig({
    this.rowSizes = AppConstants.defaultSeatRowSizes,
  }) {
    if (rowSizes.isEmpty) {
      throw ArgumentError('Seat layout must contain at least one row.');
    }
    var sum = 0;
    for (final size in rowSizes) {
      if (size <= 0) {
        throw ArgumentError('Each row must have a positive seat count.');
      }
      sum += size;
    }
    if (sum != AppConstants.totalSeatsPerSession) {
      throw ArgumentError(
        'Total seats across rows must equal '
        '${AppConstants.totalSeatsPerSession}, got $sum.',
      );
    }
  }

  final List<int> rowSizes;

  int get totalSeats => AppConstants.totalSeatsPerSession;
  int get rowCount => rowSizes.length;

  /// Builds rows of sequential 1-based seat numbers (e.g., [[1..8], ..., [41..47]]).
  List<List<int>> buildSeatRows() {
    final rows = <List<int>>[];
    var nextSeatNumber = 1;
    for (final size in rowSizes) {
      final row = List<int>.generate(size, (index) => nextSeatNumber + index);
      rows.add(row);
      nextSeatNumber += size;
    }
    return rows;
  }

  /// Resolves the 1-based row and column position for a seat number (1..47).
  SeatPosition positionOf(int seatNumber) {
    if (seatNumber < 1 || seatNumber > totalSeats) {
      throw RangeError.range(seatNumber, 1, totalSeats, 'seatNumber');
    }
    var remaining = seatNumber;
    for (var rowIndex = 0; rowIndex < rowSizes.length; rowIndex++) {
      final size = rowSizes[rowIndex];
      if (remaining <= size) {
        return SeatPosition(
          seatNumber: seatNumber,
          rowNumber: rowIndex + 1,
          columnNumber: remaining,
        );
      }
      remaining -= size;
    }
    throw StateError('Unreachable seat position for seat $seatNumber.');
  }
}
