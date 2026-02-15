import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/enterprise_provider.dart';
import '../../utils/app_colors.dart';
import 'package:intl/intl.dart';

class EnterpriseDetailScreen extends ConsumerWidget {
  final String enterpriseId;
  const EnterpriseDetailScreen({super.key, required this.enterpriseId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(enterpriseProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: state.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
        ),
        error: (e, _) => _buildErrorState(context, ref, e.toString()),
        data: (list) {
          final ent = list.firstWhere(
                (e) => e.id.toString() == enterpriseId,
            orElse: () => throw Exception("Entreprise non trouvée"),
          );

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: () => context.pop(),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.edit_rounded, size: 20),
                      onPressed: () => context.push('/edit-enterprise/$enterpriseId'),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primary,
                              AppColors.primary.withOpacity(0.8),
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 15,
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 55,
                                backgroundColor: Colors.white.withOpacity(0.1),
                                backgroundImage: (ent.logoUrl != null && ent.logoUrl!.isNotEmpty)
                                    ? NetworkImage(ent.logoUrl!)
                                    : null,
                                child: (ent.logoUrl == null || ent.logoUrl!.isEmpty)
                                    ? const Icon(Icons.business_rounded, size: 45, color: Colors.white)
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              ent.name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildQuickActions(ent),
                    const SizedBox(height: 32),
                    _buildSectionHeader('COORDONNÉES', Icons.contact_phone_outlined),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                      icon: Icons.phone_rounded,
                      label: "Téléphone",
                      value: ent.phone,
                      color: Colors.green,
                      onTap: () => _launchPhone(ent.phone),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.email_rounded,
                      label: "Email",
                      value: ent.email,
                      color: Colors.orange,
                      onTap: () => _launchEmail(ent.email),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.location_on_rounded,
                      label: "Adresse",
                      value: ent.address,
                      color: Colors.purple,
                      onTap: () => _launchMaps(ent.address),
                    ),
                    const SizedBox(height: 32),
                    _buildSectionHeader('INFORMATIONS LÉGALES', Icons.info_outline_rounded),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      icon: Icons.qr_code_rounded,
                      label: "ID Structure",
                      value: "#${ent.id}",
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.calendar_today_rounded,
                      label: "Membre depuis",
                      value: DateFormat('dd MMMM yyyy', 'fr_FR').format(ent.createdAt),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.grey,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(dynamic ent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionItem(
            icon: Icons.phone_rounded,
            label: "Appeler",
            color: Colors.green,
            onTap: () => _launchPhone(ent.phone),
            enabled: ent.phone != null && ent.phone!.isNotEmpty,
          ),
          _buildActionItem(
            icon: Icons.email_rounded,
            label: "Email",
            color: Colors.orange,
            onTap: () => _launchEmail(ent.email),
            enabled: ent.email != null && ent.email!.isNotEmpty,
          ),
          _buildActionItem(
            icon: Icons.map_rounded,
            label: "Localiser",
            color: Colors.blue,
            onTap: () => _launchMaps(ent.address),
            enabled: ent.address != null && ent.address!.isNotEmpty,
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.3,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String? value,
    required Color color,
    VoidCallback? onTap,
  }) {
    final bool hasValue = value != null && value.isNotEmpty;
    return GestureDetector(
      onTap: hasValue ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FB),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(
                    hasValue ? value : "Non renseigné",
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            if (hasValue) const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, size: 60, color: Colors.red),
          const SizedBox(height: 16),
          Text(error, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => ref.refresh(enterpriseProvider),
            child: const Text("Réessayer"),
          ),
        ],
      ),
    );
  }

  // --- LOGIQUE DE LANCEMENT ---
  void _launchPhone(String? phone) {
    if (phone == null || phone.isEmpty) return;
    // Logique: launchUrl(Uri.parse('tel:$phone'));
  }

  void _launchEmail(String? email) {
    if (email == null || email.isEmpty) return;
    // Logique: launchUrl(Uri.parse('mailto:$email'));
  }

  void _launchMaps(String? address) {
    if (address == null || address.isEmpty) return;
    // Logique: launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=$address'));
  }
}