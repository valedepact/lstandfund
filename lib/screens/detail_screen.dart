import 'package:flutter/material.dart';
import '../models/item_model.dart';

class ItemDetailScreen extends StatelessWidget {
  final LostItem item;
  final VoidCallback onBack;

  const ItemDetailScreen({super.key, required this.item, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Stack(
            children: [
              Image.network(item.image, height: 350, width: double.infinity, fit: BoxFit.cover),
              Positioned(
                top: 50,
                left: 20,
                child: IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.black.withOpacity(0.2)),
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              transform: Matrix4.translationValues(0, -30, 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(item.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.indigo[50], borderRadius: BorderRadius.circular(12)),
                        child: Text("+${item.karma} Karma", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4F46E5))),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item.location, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  const Text("Description", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(item.description, style: const TextStyle(color: Colors.grey, height: 1.5)),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text("CONTACT REPORTER", style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}