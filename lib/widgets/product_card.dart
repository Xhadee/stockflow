import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ProductCard({super.key, required this.product, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    int stock = product['stock'];
    int threshold = product['low'];

    Color stockColor = stock == 0
        ? Colors.grey
        : (stock <= threshold ? Colors.red : Colors.green);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            // Image ou Initiales
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(color: stockColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.inventory_2, color: stockColor),
            ),
            const SizedBox(width: 15),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(product['category'], style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  const SizedBox(height: 5),
                  Text("${product['price']} F", style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF18534F))),
                ],
              ),
            ),

            // Badge Stock
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: stockColor, borderRadius: BorderRadius.circular(20)),
                  child: Text("$stock", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  onPressed: onDelete, // Ou ouvrir un menu d'actions
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}