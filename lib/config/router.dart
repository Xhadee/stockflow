import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/user_provider.dart';

// --- Auth Screens ---
import 'package:stockflow/screens/auth/forgot_password_screen.dart';
import 'package:stockflow/screens/auth/logout_screen.dart';
import 'package:stockflow/screens/auth/register_screen.dart';
import 'package:stockflow/screens/auth/welcome_screen.dart';
import 'package:stockflow/screens/auth/login_screen.dart';

// --- Dashboard ---
import 'package:stockflow/screens/dashboard/dashboard_screen.dart';

// --- Layout ---
import 'package:stockflow/screens/layout/layout.dart';

// --- Customers ---
import 'package:stockflow/screens/customer/add_edit_customer_screen.dart';
import 'package:stockflow/screens/customer/customer_detail_screen.dart';
import 'package:stockflow/screens/customer/customer_list_screen.dart';

// --- Orders ---
import 'package:stockflow/screens/order/add_edit_order_screen.dart';
import 'package:stockflow/screens/order/order_detail_screen.dart';
import 'package:stockflow/screens/order/order_list_screen.dart';

// --- Products ---
import 'package:stockflow/screens/products/add_edit_product_screen.dart';
import 'package:stockflow/screens/products/product_detail_screen.dart';
import 'package:stockflow/screens/products/product_list_screen.dart';

// --- Enterprises ---
import 'package:stockflow/screens/enterprise/add_edit_enterprise_screen.dart';
import 'package:stockflow/screens/enterprise/enterprise_list_screen.dart';
import 'package:stockflow/screens/enterprise/enterprise_detail_screen.dart';

// --- Suppliers ---
import 'package:stockflow/screens/supplier/add_edit_supplier_screen.dart';
import 'package:stockflow/screens/supplier/supplier_list_screen.dart';
import 'package:stockflow/screens/supplier/supplier_detail_screen.dart';

// --- Inventory ---
import 'package:stockflow/screens/inventory/add_movement_screen.dart';
import 'package:stockflow/screens/inventory/alerts_screen.dart';
import 'package:stockflow/screens/inventory/movement_list_screen.dart';
import 'package:stockflow/screens/inventory/stock_movement_list_screen.dart';

// --- Settings ---
import 'package:stockflow/screens/settings/settings_screen.dart';
import 'package:stockflow/screens/settings/profile_screen.dart';
import 'package:stockflow/screens/settings/user_management_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // On écoute l'utilisateur (on garde la référence pour plus tard)
  final authState = ref.watch(selectedUserProvider);

  return GoRouter(
    // 🔹 On change l'entrée sur /dashboard pour tester ton nouveau design
    initialLocation: '/dashboard',

    redirect: (context, state) {
      // Temporairement désactivé pour éviter le blocage sur WelcomeScreen
      // et l'erreur Null Check operator.
      return null;
    },

    routes: [
      // Routes Auth hors Layout
      GoRoute(path: '/', builder: (context, state) => WelcomeScreen()),
      GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => RegisterScreen()),
      GoRoute(path: '/forgot-password', builder: (context, state) => ForgotPasswordScreen()),
      GoRoute(path: '/logout', builder: (context, state) => LogoutScreen()),

      // -------------------------------------------------------
      // ShellRoute : C'est l'enveloppe (Layout) pour les pages protégées
      // -------------------------------------------------------
      ShellRoute(
        builder: (context, state, child) {
          // 🔹 IMPORTANT : On retourne le Layout avec l'enfant
          return Layout(child: child);
        },
        routes: [
          // Dashboard
          GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),

          // Clients
          GoRoute(path: '/customers', builder: (context, state) => const CustomerListScreen()),
          GoRoute(path: '/customers/:id', builder: (context, state) => CustomerDetailScreen(customerId: state.pathParameters['id']!)),
          GoRoute(path: '/customers/add', builder: (context, state) => const AddEditCustomerScreen()),
          GoRoute(path: '/customers/edit/:id', builder: (context, state) => AddEditCustomerScreen(customerId: state.pathParameters['id']!)),

          // Commandes
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrderListScreen(),
            routes: [
              GoRoute(path: 'add', builder: (context, state) => const AddEditOrderScreen()),
              GoRoute(
                path: ':id',
                builder: (context, state) => OrderDetailScreen(orderId: state.pathParameters['id']!),
                routes: [
                  GoRoute(path: 'edit', builder: (context, state) => AddEditOrderScreen(orderId: state.pathParameters['id']!)),
                ],
              ),
            ],
          ),

          // Produits
          GoRoute(path: '/products', builder: (context, state) => const ProductListScreen()),
          GoRoute(path: '/product-detail/:id', builder: (context, state) => ProductDetailScreen(productId: state.pathParameters['id']!)),
          GoRoute(path: '/add-product', builder: (context, state) => const AddEditProductScreen()),
          GoRoute(path: '/edit-product/:id', builder: (context, state) => AddEditProductScreen(productId: state.pathParameters['id']!)),

          // Entreprises
          GoRoute(path: '/enterprises', builder: (context, state) => const EnterpriseListScreen()),
          GoRoute(path: '/enterprise-details/:id', builder: (context, state) => EnterpriseDetailScreen(enterpriseId: state.pathParameters['id']!)),
          GoRoute(path: '/add-enterprise', builder: (context, state) => const AddEditEnterpriseScreen()),
          GoRoute(path: '/edit-enterprise/:id', builder: (context, state) => AddEditEnterpriseScreen(enterpriseId: state.pathParameters['id'])),

          // Fournisseurs
          GoRoute(path: '/suppliers', builder: (context, state) => const SupplierListScreen()),
          GoRoute(path: '/supplier-details/:id', builder: (context, state) => SupplierDetailsScreen(supplierId: state.pathParameters['id']!)),
          GoRoute(path: '/add-supplier', builder: (context, state) => const AddEditSupplierScreen()),
          GoRoute(path: '/edit-supplier/:id', builder: (context, state) => AddEditSupplierScreen(supplierId: state.pathParameters['id'])),

          // Inventaire
          GoRoute(path: '/movements', builder: (context, state) => const MovementListScreen()),
          GoRoute(path: '/movement-alerts', builder: (context, state) => const AlertsScreen()),
          GoRoute(path: '/add-movement', builder: (context, state) => const AddMovementScreen()),
          GoRoute(
            path: '/stock-movements',
            builder: (context, state) {
              final data = state.extra as Map<String, dynamic>;
              return StockMovementListScreen(
                productId: data['productId'],
                productName: data['productName'],
              );
            },
          ),

          // Paramètres
          GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
          GoRoute(path: '/profile-setting', builder: (context, state) => const ProfileScreen()),
          GoRoute(path: '/user-management', builder: (context, state) => const UserManagementScreen()),
        ],
      ),
    ],
  );
});