// components/layout/custom_sidebar.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/enterprise_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../models/enterprise_model.dart'; // ✅ Ajout de l'import
import '../../utils/app_colors.dart';

class CustomSidebar extends ConsumerWidget {
  const CustomSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enterpriseState = ref.watch(enterpriseProvider);
    final selectedUser = ref.watch(selectedUserProvider);

    return Drawer(
      backgroundColor: Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            _buildUserHeader(context, selectedUser),
            const SizedBox(height: 8),
            _buildSectionTitle(context),

            Expanded(
              child: enterpriseState.when(
                data: (list) => ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: list.length + 2,
                  itemBuilder: (context, index) {
                    if (index < list.length) {
                      final ent = list[index];
                      // Logique simple pour l'entreprise active
                      bool isActive = index == 0;
                      return _buildEnterpriseTile(context, ent, isActive);
                    }

                    if (index == list.length) return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      child: Divider(height: 1, color: Color(0xFFEEEEEE)),
                    );

                    return _buildSettingsLinks(context);
                  },
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                error: (e, _) => _buildErrorState(),
              ),
            ),

            _buildLogoutButton(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context, UserModel? user) {
    final colors = [
      AppColors.primary,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.teal,
      Colors.pink,
    ];

    // ✅ CORRECTION : Utilisation de user.uid (au lieu de .id)
    int colorIndex = 0;
    if (user?.uid != null) {
      colorIndex = (user!.uid.hashCode.abs() % colors.length);
    }
    final color = colors[colorIndex];

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.1), color.withOpacity(0.02)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              context.pop();
              context.push('/profile-setting');
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withOpacity(0.7)],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: const Center(
                child: Icon(Icons.face_6_rounded, color: Colors.white, size: 30),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? "Utilisateur", // ✅ CORRECTION : .name au lieu de .displayName
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textDark),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.email_outlined, size: 12, color: AppColors.textGrey.withOpacity(0.7)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        user?.email ?? "email@exemple.com",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ CORRECTION : Changement de dynamic ent vers EnterpriseModel ent
  Widget _buildEnterpriseTile(BuildContext context, EnterpriseModel ent, bool isActive) {
    final colors = [
      AppColors.primary,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.teal,
      Colors.pink,
    ];
    // ✅ Utilisation de ent.id (qui est un int dans ton modèle Enterprise)
    final color = colors[ent.id.hashCode.abs() % colors.length];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isActive ? Border.all(color: color.withOpacity(0.2)) : null,
      ),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isActive ? [color, color.withOpacity(0.7)] : [Colors.grey.shade100, Colors.grey.shade50],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              ent.name.isNotEmpty ? ent.name[0].toUpperCase() : "?",
              style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade600, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        title: Text(ent.name, style: TextStyle(fontWeight: isActive ? FontWeight.w800 : FontWeight.w600, fontSize: 14)),
        onTap: () {
          context.pop();
          context.push('/enterprise-details/${ent.id}');
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("MES ENTREPRISES", style: TextStyle(color: Color(0xFF6F767E), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
          GestureDetector(
            onTap: () {
              context.pop();
              context.push('/add-enterprise');
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsLinks(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.settings_outlined, color: AppColors.textGrey),
      title: const Text("Paramètres généraux", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      onTap: () {
        context.pop();
        context.push('/settings');
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
        title: const Text("Déconnexion", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
        onTap: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Déconnexion'),
              content: const Text('Voulez-vous vraiment vous déconnecter ?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmer')),
              ],
            ),
          );

          if (confirm == true && context.mounted) {
            // ✅ Utilisation correcte du contrôleur
            await ref.read(authControllerProvider).signOut();
            if (context.mounted) context.go('/login');
          }
        },
      ),
    );
  }

  Widget _buildErrorState() {
    return const Center(child: Text("Erreur de chargement", style: TextStyle(fontSize: 12, color: Colors.red)));
  }
}