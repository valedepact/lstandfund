import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../data/app_data.dart';

class MapScreen extends StatefulWidget {
  final Function(LostItem) onItemTap;
  const MapScreen({super.key, required this.onItemTap});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LostItem? _hoveredItem;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Container(
              color: const Color(0xFFE5E7EB),
              child: CustomPaint(
                painter: MapGridPainter(),
                size: Size.infinite,
              ),
            ),
            ...AppData.mockItems.map((item) => Positioned(
              top: constraints.maxHeight * item.top,
              left: constraints.maxWidth * item.left,
              child: GestureDetector(
                onTap: () => setState(() => _hoveredItem = item),
                child: AnimatedScale(
                  scale: _hoveredItem?.id == item.id ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                      border: Border.all(
                        color: _hoveredItem?.id == item.id ? const Color(0xFF4F46E5) : Colors.white,
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(item.image),
                      onBackgroundImageError: (exception, stackTrace) {
                        // Handle image loading error
                      },
                      child: item.image.isEmpty ? Icon(
                        item.type == 'lost' ? Icons.search : Icons.camera_alt,
                        color: Colors.grey,
                      ) : null,
                    ),
                  ),
                ),
              ),
            )),
            if (_hoveredItem != null)
              Positioned(
                bottom: 120,
                left: 24,
                right: 24,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(_hoveredItem!.image, width: 60, height: 60, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_hoveredItem!.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(_hoveredItem!.location, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _hoveredItem!.type == 'lost' ? Colors.red[100] : Colors.green[100],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _hoveredItem!.type.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: _hoveredItem!.type == 'lost' ? Colors.red : Colors.green,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => widget.onItemTap(_hoveredItem!),
                        icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        style: IconButton.styleFrom(backgroundColor: Colors.indigo[50]),
                      )
                    ],
                  ),
                ),
              ),
            
            // Map Controls
            Positioned(
              top: 50,
              right: 20,
              child: Column(
                children: [
                  FloatingActionButton.small(
                    onPressed: () {
                      // Zoom in functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Zoom in - Feature coming soon!")),
                      );
                    },
                    backgroundColor: Colors.white,
                    child: const Icon(Icons.add, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    onPressed: () {
                      // Zoom out functionality
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Zoom out - Feature coming soon!")),
                      );
                    },
                    backgroundColor: Colors.white,
                    child: const Icon(Icons.remove, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    onPressed: () {
                      // Center on user location
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Centering on your location...")),
                      );
                    },
                    backgroundColor: const Color(0xFF4F46E5),
                    child: const Icon(Icons.my_location, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // Filter Toggle
            Positioned(
              top: 50,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.filter_list, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      "All Items (${AppData.mockItems.length})",
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }
    );
  }
}

class MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.grey[400]!..strokeWidth = 1.0;
    for (double i = 0; i < size.width; i += 30) {
      for (double j = 0; j < size.height; j += 30) {
        canvas.drawCircle(Offset(i, j), 1.0, paint);
      }
    }
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}