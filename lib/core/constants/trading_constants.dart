import 'package:tickora/core/money/money.dart';

/// Virtual funds credited to a new wallet on first launch: ₹1,00,000.
const Money kStartingWallet = Money(10000000);

/// NSE minimum price step (₹0.05). Every simulated price is a multiple of it.
const Money kTickSize = Money(5);

/// Upper bound on one order's quantity. Keeps input sane and keeps
/// `quantity × price` far away from integer overflow.
const int kMaxOrderQuantity = 100000;
