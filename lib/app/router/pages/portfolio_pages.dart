import 'package:flutter/widgets.dart';
import 'package:tickora/features/portfolio/presentation/screens/order_confirmation_screen.dart';
import 'package:tickora/features/portfolio/presentation/screens/portfolio_screen.dart';

// Route widgets for the portfolio feature (holdings, orders, confirmation):
// wire blocs here, render the screen.

Widget portfolioPage({required bool showOrders}) =>
    PortfolioScreen(showOrders: showOrders);

Widget confirmationPage(String orderId) =>
    OrderConfirmationScreen(orderId: orderId);
