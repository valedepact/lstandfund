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