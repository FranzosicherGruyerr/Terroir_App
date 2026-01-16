import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/network/supabase_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/home/presentation/screens/consumer_screen.dart';
import 'features/home/presentation/screens/delivery_screen.dart';
import 'features/home/presentation/screens/agent_screen.dart';
import 'features/home/presentation/screens/relay_screen.dart';
import 'features/producer/presentation/providers/producer_provider.dart';
import 'features/producer/presentation/screens/stock_list_screen.dart';
import 'features/producer/presentation/screens/add_product_screen.dart';
import 'features/producer/presentation/screens/edit_product_screen.dart';
import 'features/producer/presentation/screens/orders_management_screen.dart';
import 'features/producer/domain/entities/product.dart';
import 'features/producer/presentation/screens/qr_scanner_screen.dart';
import 'features/consumer/presentation/providers/cart_provider.dart';
import 'features/consumer/data/repositories/consumer_repository.dart';
import 'features/consumer/presentation/screens/product_catalog_screen.dart';
import 'features/consumer/presentation/screens/cart_screen.dart';
import 'features/consumer/presentation/screens/order_confirmation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseClientManager.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) => AuthRepository(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            Provider.of<AuthRepository>(context, listen: false),
          ),
        ),
        Provider<ConsumerRepository>(
          create: (_) => ConsumerRepository(),
        ),
        ChangeNotifierProvider<ProducerProvider>(
          create: (_) => ProducerProvider(),
        ),
        ChangeNotifierProvider<CartProvider>(
          create: (context) => CartProvider(
            Provider.of<ConsumerRepository>(context, listen: false),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Terroir Connect',
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
        routes: {
          '/home': (context) => const HomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/consumer': (context) => const ConsumerScreen(),
          '/consumer/catalog': (context) => const ProductCatalogScreen(),
          '/consumer/cart': (context) => const CartScreen(),
          '/consumer/confirmation': (context) =>
              const OrderConfirmationScreen(),
          '/producer/stock': (context) => const StockListScreen(),
          '/producer/add-product': (context) => const AddProductScreen(),
          '/producer/edit-product': (context) {
            final product =
                ModalRoute.of(context)!.settings.arguments as Product;
            return EditProductScreen(product: product);
          },
          '/producer/orders': (context) => const OrdersManagementScreen(),
          '/producer/qr-scanner': (context) => const QRScannerScreen(),
          '/delivery': (context) => const DeliveryScreen(),
          '/agent': (context) => const AgentScreen(),
          '/relay': (context) => const RelayScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (authProvider.isLoggedIn) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
