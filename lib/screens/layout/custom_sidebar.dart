import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/enterprise_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';

class CustomSidebar extends ConsumerWidget {
  const CustomSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enterpriseState = ref.watch(enterpriseProvider);
    final selectedUser = ref.watch(selectedUserProvider);

    // Extraction de la lettre de l'avatar depuis notre UserModel
    String avatarLetter = (selectedUser?.displayName != null && selectedUser!.displayName.isNotEmpty)
        ? selectedUser.displayName[0].toUpperCase()
        : "?";

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            _buildUserHeader(context, selectedUser, avatarLetter),
            _buildSectionTitle(context),

            Expanded(
              child: enterpriseState.when(
                data: (list) => ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ...list.map((ent) => ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        child: Text(
                          ent.name[0].toUpperCase(),
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        ent.name,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      trailing: const Icon(Icons.check_circle_outline, size: 18, color: Colors.green), // Indicateur optionnel
                      onTap: () {
                        context.pop(); // Ferme le drawer
                        context.go('/dashboard');
                      },
                    )),
                    const Divider(indent: 16, endIndent: 16),
                    _buildSettingsLinks(context),
                  ],
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text("Erreur de chargement", textAlign: TextAlign.center, style: TextStyle(color: Colors.red[300])),
                  ),
                ),
              ),
            ),

            _buildLogoutButton(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context, UserModel? user, String letter) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey.shade50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              context.pop();
              context.push('/profile-setting');
            },
            child: CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary,
              child: Text(letter, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user?.displayName ?? "Utilisateur",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A1D1F)),
          ),
          Text(
            user?.email ?? "email@exemple.com",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "MES ENTREPRISES",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 22, color: AppColors.primary),
            onPressed: () {
              context.pop();
              context.push('/add-enterprise');
            },
          )
        ],
      ),
    );
  }

  Widget _buildSettingsLinks(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.settings_outlined, color: Color(0xFF6F767E)),
      title: const Text("Paramètres", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      onTap: () {
        context.pop();
        context.push('/settings');
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
          title: const Text(
            "Déconnexion",
            style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          onTap: () async {
            // Déconnexion réelle via Firebase
            await ref.read(authControllerProvider).signOut();
            if (context.mounted) {
              context.go('/login');
            }
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}