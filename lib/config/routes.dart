import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/main_screen.dart';
import '../screens/products/products_screen.dart';
import '../screens/products/product_form_screen.dart';
import '../screens/clients/clients_screen.dart';
import '../screens/clients/client_form_screen.dart';
import '../screens/clients/client_detail_screen.dart';
import '../screens/sales/sales_screen.dart';
import '../screens/sales/new_sale_screen.dart';
import '../screens/sales/sale_detail_screen.dart';
import '../screens/sales/payment_screen.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const MainScreen());
      case '/products':
        return MaterialPageRoute(builder: (_) => const ProductsScreen());
      case '/products/new':
        return MaterialPageRoute(builder: (_) => const ProductFormScreen());
      case '/products/edit':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ProductFormScreen(product: args['product']),
        );
      case '/clients':
        return MaterialPageRoute(builder: (_) => const ClientsScreen());
      case '/clients/new':
        return MaterialPageRoute(builder: (_) => const ClientFormScreen());
      case '/clients/edit':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ClientFormScreen(client: args['client']),
        );
      case '/clients/detail':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ClientDetailScreen(clientId: args['client_id']),
        );
      case '/sales':
        return MaterialPageRoute(builder: (_) => const SalesScreen());
      case '/sales/new':
        return MaterialPageRoute(builder: (_) => const NewSaleScreen());
      case '/sales/detail':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => SaleDetailScreen(saleId: args['sale_id']),
        );
      case '/sales/payment':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PaymentScreen(
            saleId: args['sale_id'],
            pendingBalance: args['pending_balance'],
          ),
        );
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }
}
