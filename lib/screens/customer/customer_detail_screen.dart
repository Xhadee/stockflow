import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Pour Clipboard
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/customer_provider.dart';
import '../../models/customer_model.dart';

class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerState = ref.watch(customerProvider);

    return customerState.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) => Scaffold(appBar: AppBar(), body: Center(child: Text('Erreur: $error'))),
      data: (customers) {
        final customer = customers.firstWhere(
              (c) => c.id == customerId,
          orElse: () => CustomerModel(id: '', name: 'Inconnu', phone: '', email: '', address: ''),
        );

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(title: const Text('Profil Client')),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(customer),
                const SizedBox(height: 20),
                _buildInfoCard(context, customer),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(CustomerModel customer) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: Colors.blueAccent,
            child: Text(customer.name[0].toUpperCase(),
                style: const TextStyle(fontSize: 35, color: Colors.white)),
          ),
          const SizedBox(height: 15),
          Text(customer.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, CustomerModel customer) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          _buildDetailItem(context, Icons.phone, "Téléphone", customer.phone),
          const Divider(height: 1),
          _buildDetailItem(context, Icons.email, "Email", customer.email),
          const Divider(height: 1),
          _buildDetailItem(context, Icons.location_on, "Adresse", customer.address),
        ],
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value.isEmpty ? "Non renseigné" : value,
          style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500)),
      trailing: value.isNotEmpty
          ? IconButton(
        icon: const Icon(Icons.copy, size: 20, color: Colors.grey),
        onPressed: () {
          Clipboard.setData(ClipboardData(text: value));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label copié !'), duration: const Duration(seconds: 1)),
          );
        },
      )
          : null,
    );
  }
}