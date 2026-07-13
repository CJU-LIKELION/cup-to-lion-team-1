import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/app_state.dart';
import '../../../models/item.dart';
import '../../../theme/app_theme.dart';

class MockMapView extends StatefulWidget {
  final String selectedCategory;
  final String searchQuery;

  const MockMapView({
    super.key,
    required this.selectedCategory,
    required this.searchQuery,
  });

  @override
  State<MockMapView> createState() => _MockMapViewState();
}

class _MockMapViewState extends State<MockMapView> {
  Item? _selectedItem;

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    
    // Filter items based on category and query
    final filteredItems = appState.items.where((item) {
      final matchesCategory = widget.selectedCategory == '전체' || item.category == widget.selectedCategory;
      final matchesSearch = item.title.toLowerCase().contains(widget.searchQuery.toLowerCase()) ||
          item.description.toLowerCase().contains(widget.searchQuery.toLowerCase());
      return matchesCategory && matchesSearch && !item.isRentConfirmed;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final mapWidth = constraints.maxWidth;
        final mapHeight = constraints.maxHeight;

        return Stack(
          children: [
            // 1. Vector Map Background
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedItem = null;
                });
              },
              child: CustomPaint(
                size: Size(mapWidth, mapHeight),
                painter: MapPainter(),
              ),
            ),

            // 2. Interactive Map Pins
            ...filteredItems.map((item) {
              final xPos = item.mapX * mapWidth;
              final yPos = item.mapY * mapHeight;
              final isSelected = _selectedItem?.id == item.id;

              return Positioned(
                left: xPos - 20,
                top: yPos - 45,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedItem = item;
                    });
                  },
                  child: AnimatedScale(
                    scale: isSelected ? 1.25 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primaryForest : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              )
                            ],
                            border: Border.all(
                              color: isSelected ? Colors.white : AppTheme.primaryForest,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getCategoryIcon(item.category),
                                size: 12,
                                color: isSelected ? Colors.white : AppTheme.primaryForest,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${item.pricePerDay ~/ 1000}천원',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : AppTheme.primaryForest,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Pin Pointer
                        CustomPaint(
                          size: const Size(10, 6),
                          painter: TrianglePainter(
                            color: isSelected ? AppTheme.primaryForest : Colors.white,
                            borderColor: isSelected ? Colors.white : AppTheme.primaryForest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // 3. Floating Bottom Preview Card
            if (_selectedItem != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: AnimatedOpacity(
                  opacity: _selectedItem != null ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 350),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/item_detail',
                          arguments: _selectedItem,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        height: 110,
                        child: Row(
                          children: [
                            // Thumbnail Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                _selectedItem!.imageUrls[0],
                                width: 86,
                                height: 86,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryForest.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _selectedItem!.category,
                                      style: const TextStyle(
                                        color: AppTheme.primaryForest,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _selectedItem!.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        '1일 ${_selectedItem!.pricePerDay.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}원',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryForest,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(Icons.location_on_outlined, size: 12, color: Colors.grey),
                                      const SizedBox(width: 2),
                                      const Text(
                                        '300m',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case '공구':
        return Icons.build;
      case '캠핑':
        return Icons.terrain;
      case '생활가전':
        return Icons.electrical_services;
      case '육아':
        return Icons.child_friendly;
      default:
        return Icons.eco;
    }
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  TrianglePainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final borderPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Vector Custom Map Drawing for Premium aesthetic UI
class MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background grass fill
    final bgPaint = Paint()..color = const Color(0xFFEFF5F2);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // River paint
    final riverPaint = Paint()
      ..color = const Color(0xFFCFE3FC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round;

    final riverPath = Path()
      ..moveTo(-20, h * 0.7)
      ..cubicTo(w * 0.3, h * 0.65, w * 0.5, h * 0.85, w + 20, h * 0.75);
    canvas.drawPath(riverPath, riverPaint);

    // Green Eco-Park area
    final parkPaint = Paint()..color = const Color(0xFFD4E8DC);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.8, h * 0.3), width: 140, height: 100),
      parkPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.15, h * 0.25), width: 110, height: 80),
      parkPaint,
    );

    // Road outlines
    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;

    final roadBorderPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    // Cross roads path
    final roadPath1 = Path()
      ..moveTo(w * 0.5, -20)
      ..lineTo(w * 0.5, h + 20);

    final roadPath2 = Path()
      ..moveTo(-20, h * 0.5)
      ..lineTo(w + 20, h * 0.5);

    final roadPath3 = Path()
      ..moveTo(-20, h * 0.2)
      ..lineTo(w * 0.5, h * 0.5)
      ..lineTo(w + 20, h * 0.2);

    canvas.drawPath(roadPath1, roadBorderPaint);
    canvas.drawPath(roadPath1, roadPaint);

    canvas.drawPath(roadPath2, roadBorderPaint);
    canvas.drawPath(roadPath2, roadPaint);

    canvas.drawPath(roadPath3, roadBorderPaint);
    canvas.drawPath(roadPath3, roadPaint);

    // Grid details for standard maps
    final gridPaint = Paint()
      ..color = Colors.black.withOpacity(0.02)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (double i = 0; i < w; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, h), gridPaint);
    }
    for (double i = 0; i < h; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(w, i), gridPaint);
    }

    // Draw little green trees on park
    _drawTree(canvas, w * 0.76, h * 0.28);
    _drawTree(canvas, w * 0.82, h * 0.32);
    _drawTree(canvas, w * 0.12, h * 0.24);
    _drawTree(canvas, w * 0.18, h * 0.26);

    // Neighborhood text markers
    const textStyle = TextStyle(
      color: Color(0xFF7E8B83),
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.2,
    );

    _drawText(canvas, '역삼 숲공원', Offset(w * 0.72, h * 0.21), textStyle);
    _drawText(canvas, '에코 타운', Offset(w * 0.1, h * 0.17), textStyle);
    _drawText(canvas, '양재천 지류', Offset(w * 0.35, h * 0.77), textStyle.copyWith(color: const Color(0xFF8BA5C6)));
  }

  void _drawTree(Canvas canvas, double x, double y) {
    final trunkPaint = Paint()..color = const Color(0xFF8B5A2B);
    final leavesPaint = Paint()..color = const Color(0xFF2E7D32);

    canvas.drawRect(Rect.fromLTWH(x - 2, y, 4, 8), trunkPaint);
    canvas.drawCircle(Offset(x, y - 2), 6, leavesPaint);
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
