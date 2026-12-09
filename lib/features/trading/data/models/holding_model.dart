import 'package:tickora/core/database/db_schema.dart';
import 'package:tickora/core/money/money.dart';
import 'package:tickora/features/portfolio/domain/entities/holding.dart';

/// Maps `holding` rows to [Holding].
abstract final class HoldingModel {
  /// Throws [FormatException] for a row the schema should never allow; the
  /// repository turns that into a storage failure.
  static Holding fromRow(Map<String, Object?> row) {
    if (row case {
      DbSchema.colSymbol: final String symbol,
      DbSchema.colQuantity: final int quantity,
      DbSchema.colCostBasisPaise: final int costBasisPaise,
    }) {
      return Holding(
        symbol: symbol,
        quantity: quantity,
        costBasis: Money(costBasisPaise),
      );
    }
    throw const FormatException('Malformed holding row');
  }
}
