import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/user_model.dart';
import '../../providers/enterprise_provider.dart';

import '../../providers/user_provider.dart';
import '../../utils/app_colors.dart';
import 'custom_sidebar.dart';

class Layout extends ConsumerWidget {
  final Widget child;
  const Layout({super.key, required this.child});

  // Détermine l'onglet actif en fonction de l'URL actuelle
  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();

    if (location.startsWith('/orders')) return 1;
    if (location.startsWith('/suppliers')) return 2;

    if (location.startsWith('/products') ||
        location.startsWith('/movements') ||
        location.startsWith('/stock-movements') ||
        location.startsWith('/add-product') ||
        location.startsWith('/movement-alerts')) {
      return 3;
    }

    return 0; // Dashboard par défaut
  }

  // ✅ Fonction pour extraire la première lettre de l'email
  String _getAvatarLetter(UserModel? user) {
    if (user == null) return "?";



    // Sinon, utiliser la première lettre de l'email
    if (user.email != null && user.email!.isNotEmpty) {
      return user.email![0].toUpperCase();
    }

    return "?";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enterpriseState = ref.watch(enterpriseProvider);
    final selectedUser = ref.watch(selectedUserProvider);

    // ✅ Utilisation de la fonction pour obtenir la lettre
    final String avatarLetter = _getAvatarLetter(selectedUser);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      drawer: const CustomSidebar(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: enterpriseState.when(
          data: (list) => Text(
            list.isNotEmpty ? list.first.name : "StockFlow",
            style: const TextStyle(
              color: Color(0xFF1A1D1F),
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          loading: () => const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, __) => const Text("StockFlow", style: TextStyle(color: Colors.black87)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF6F767E)),
            onPressed: () => context.push('/movement-alerts'),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => context.push('/profile-setting'),
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary,
                child: Text(
                  avatarLetter,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Divider(height: 1, color: Colors.grey.withOpacity(0.1)),
        ),
      ),
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, -2)
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _calculateSelectedIndex(context),
          onTap: (index) {
            final paths = ['/dashboard', '/orders', '/suppliers', '/products'];
            context.go(paths[index]);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: const Color(0xFF9A9FA5),
          selectedFontSize: 11,
          unselectedFontSize: 11,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.grid_view_rounded)),
              label: 'Accueil',
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.shopping_bag_outlined)),
              label: 'Ventes',
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.local_shipping_outlined)),
              label: 'Fournisseurs',
            ),
            BottomNavigationBarItem(
              icon: Padding(padding: EdgeInsets.only(bottom: 4), child: Icon(Icons.inventory_2_outlined)),
              label: 'Inventaire',
            ),
          ],
        ),
      ),
    );
  }
}