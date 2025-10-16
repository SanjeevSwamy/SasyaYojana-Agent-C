import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors, Icons;
import 'package:vector_math/vector_math_64.dart' show Vector4;
import 'land_planner.dart';

// --- Helper Maps ---
final _layerColors = <String, Color>{
  'Buffer': Colors.brown.shade400,
  'Tree': Colors.green.shade800,
  'Mid': Colors.orange.shade500,
  'Vine': Colors.purple.shade400,
  'Ground': Colors.lightGreen.shade500,
};

final _cropIcons = <String, IconData>{
  'Windbreak/Buffer': Icons.park_outlined,
  'Tree': Icons.park,
  'Mid': Icons.local_florist,
  'Vine': Icons.wine_bar,
  'Ground': Icons.grass,
  'Mango': Icons.eco,
  'Corn': Icons.grain,
  'Grape': Icons.ac_unit,
  'Pumpkin': Icons.nights_stay,
};


// --- The Main Screen Widget ---
class EditableFarmDesignerScreen extends StatefulWidget {
  final List<LayoutZone> recommendedPlan;
  final double landAreaAcres;

  const EditableFarmDesignerScreen({
    Key? key,
    required this.recommendedPlan,
    required this.landAreaAcres,
  }) : super(key: key);

  @override
  State<EditableFarmDesignerScreen> createState() => _EditableFarmDesignerScreenState();
}

class _EditableFarmDesignerScreenState extends State<EditableFarmDesignerScreen> {
  late List<LayoutZone> zones;
  final Matrix4 _transformMatrix = Matrix4.identity();
  double _rotationX = -0.9;
  double _rotationZ = 0.0;
  double _zoom = 1.0;

  int? _selectedZoneIndex;
  int? _draggedZoneIndex;
  Offset? _dragPosition;

  List<String> get _cropOptions => widget.recommendedPlan.map((z) => z.cropName).where((name) => name.isNotEmpty).toSet().toList();

  @override
  void initState() {
    super.initState();
    zones = List<LayoutZone>.from(widget.recommendedPlan.where((z) => z.layer != 'Note'));
    _updateTransformMatrix();
  }

  void _updateTransformMatrix() {
    _transformMatrix
      ..setIdentity()
      ..setEntry(3, 2, 0.001) // Perspective
      ..scale(_zoom)
      ..rotateX(_rotationX)
      ..rotateZ(_rotationZ);
  }

  // --- Interaction Logic ---

  void _handleTap(Offset tapPosition, Size size) {
    final tappedIndex = _hitTest(tapPosition, size);
    if (tappedIndex != null) {
      _editZone(tappedIndex);
    }
  }

  void _handleDragStart(Offset startPosition, Size size) {
    final tappedIndex = _hitTest(startPosition, size);
    if (tappedIndex != null) {
      setState(() {
        _draggedZoneIndex = tappedIndex;
        _dragPosition = startPosition;
      });
    }
  }

  void _handleDragUpdate(Offset newPosition) {
    if (_draggedZoneIndex != null) {
      setState(() {
        _dragPosition = newPosition;
      });
    }
  }

  void _handleDragEnd(Offset endPosition, Size size) {
    if (_draggedZoneIndex == null) return;
    
    final dropIndex = _hitTest(endPosition, size);
    if (dropIndex != null && dropIndex != _draggedZoneIndex) {
      final draggedZone = zones.removeAt(_draggedZoneIndex!);
      zones.insert(dropIndex, draggedZone);
    }
    
    setState(() {
      _draggedZoneIndex = null;
      _dragPosition = null;
    });
  }

  int? _hitTest(Offset localPosition, Size size) {
    final worldTap = _screenToWorld(localPosition, size);
    for (int i = 0; i < zones.length; i++) {
      final zoneRect = FarmPainter.getZoneRect(i, zones.length, size);
      if (zoneRect.contains(worldTap)) {
        return i;
      }
    }
    return null;
  }

  Offset _screenToWorld(Offset screen, Size size) {
    final invertedMatrix = Matrix4.inverted(_transformMatrix);
    final centeredScreen = screen - Offset(size.width / 2, size.height / 2);
    final vector = Vector4(centeredScreen.dx, centeredScreen.dy, 0, 1);
    final worldVector = invertedMatrix.transform(vector);
    return Offset(worldVector.x, worldVector.y);
  }
  
  // --- UI ---

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Interactive Farm Designer'),
        backgroundColor: Color(0xFF2c3e50),
        previousPageTitle: 'Profit',
      ),
      backgroundColor: const Color(0xFFecf0f1),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (zones.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No crop zones to display.\n\nThis can happen if no crops were selected on the previous screen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: CupertinoColors.secondaryLabel),
                ),
              ),
            );
          }

          final size = constraints.biggest;
          return GestureDetector(
            onTapUp: (details) => _handleTap(details.localPosition, size),
            onPanStart: (details) => _handleDragStart(details.localPosition, size),
            onPanUpdate: (details) {
              if (_draggedZoneIndex != null) {
                _handleDragUpdate(details.localPosition);
              } else {
                setState(() {
                  _rotationZ += details.delta.dx * 0.01;
                  _rotationX -= details.delta.dy * 0.01;
                  _updateTransformMatrix();
                });
              }
            },
            onPanEnd: (details) => _handleDragEnd(_dragPosition ?? Offset.zero, size),
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 2.5,
              onInteractionEnd: (details) {
                 setState(() {
                  _zoom = _transformMatrix.getMaxScaleOnAxis();
                });
              },
              child: CustomPaint(
                size: size,
                painter: FarmPainter(
                  zones: zones,
                  transform: _transformMatrix,
                  selectedZoneIndex: _selectedZoneIndex,
                  draggedZoneIndex: _draggedZoneIndex,
                ),
                child: _draggedZoneIndex != null && _dragPosition != null
                    ? Stack(
                        children: [
                          Positioned(
                            left: _dragPosition!.dx - 50,
                            top: _dragPosition!.dy - 25,
                            child: Opacity(
                              opacity: 0.7,
                              child: Container(
                                width: 100, height: 50,
                                decoration: BoxDecoration(
                                  color: _layerColors[zones[_draggedZoneIndex!].layer],
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black38)]
                                ),
                                child: Icon(_cropIcons[zones[_draggedZoneIndex!].layer] ?? Icons.eco, color: Colors.white),
                              ),
                            ),
                          )
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          );
        },
      ),
    );
  }

  void _editZone(int i) {
    setState(() => _selectedZoneIndex = i);
    
    String selectedCrop = zones[i].cropName;
    final initialIndex = _cropOptions.indexOf(selectedCrop);

    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Customize Zone ${i + 1}'),
        message: SizedBox(
          height: 150,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(initialItem: initialIndex),
            itemExtent: 32.0,
            onSelectedItemChanged: (int newIndex) {
              selectedCrop = _cropOptions[newIndex];
            },
            children: _cropOptions.map((c) => Center(child: Text(c))).toList(),
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Update Crop'),
            onPressed: () {
              setState(() {
                final oldZone = zones[i];
                zones[i] = LayoutZone(
                  cropName: selectedCrop,
                  layer: oldZone.layer,
                  arrangement: oldZone.arrangement,
                  rowSpacingM: oldZone.rowSpacingM,
                  plantSpacingM: oldZone.plantSpacingM,
                  notes: oldZone.notes,
                );
              });
              Navigator.pop(context);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          isDefaultAction: true,
          onPressed: () => Navigator.pop(context),
        ),
      ),
    ).whenComplete(() {
      setState(() => _selectedZoneIndex = null);
    });
  }
}


// --- The Custom Painter ---
class FarmPainter extends CustomPainter {
  final List<LayoutZone> zones;
  final Matrix4 transform;
  final int? selectedZoneIndex;
  final int? draggedZoneIndex;

  FarmPainter({
    required this.zones,
    required this.transform,
    this.selectedZoneIndex,
    this.draggedZoneIndex,
  });
  
  static Rect getZoneRect(int index, int total, Size canvasSize) {
    if (total == 0) return Rect.zero;
    final zoneHeight = (canvasSize.height * 0.6) / total;
    final zoneWidth = canvasSize.width * 0.7;
    final totalHeight = zoneHeight * total;
    
    final yPos = (index * zoneHeight) - (totalHeight / 2);
    return Rect.fromLTWH(-zoneWidth / 2, yPos, zoneWidth, zoneHeight);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.transform(transform.storage);

    for (int i = zones.length - 1; i >= 0; i--) {
       if (i == draggedZoneIndex) continue;

      final zone = zones[i];
      final isSelected = i == selectedZoneIndex;
      final zoneRect = getZoneRect(i, zones.length, size);
      final color = _layerColors[zone.layer] ?? Colors.grey;
      
      _drawZone(canvas, zoneRect, color, zone, isSelected);
    }
    canvas.restore();
  }

  void _drawZone(Canvas canvas, Rect rect, Color color, LayoutZone zone, bool isSelected) {
    const double depth = 15.0;
    final Paint fillPaint = Paint()..color = color;
    final Paint strokePaint = Paint()
      ..color = isSelected ? Colors.cyanAccent : Colors.black.withOpacity(0.3)
      ..strokeWidth = isSelected ? 3.0 : 1.0
      ..style = PaintingStyle.stroke;
    
    final topPath = Path()..addRect(rect);
    final bottomPath = topPath.shift(const Offset(0, depth));

    final bottomFill = Paint()..color = Color.lerp(color, Colors.black, 0.3)!;
    canvas.drawPath(bottomPath, bottomFill);
    
    final sidePaint = Paint()..color = Color.lerp(color, Colors.black, 0.15)!;
    final rightSide = Path()
      ..moveTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.right, rect.bottom + depth)
      ..lineTo(rect.right, rect.top + depth)
      ..close();
    canvas.drawPath(rightSide, sidePaint);
    
    if(isSelected) {
      final glowPaint = Paint()
        ..color = Colors.cyanAccent.withOpacity(0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
      canvas.drawPath(topPath, glowPaint);
    }
    canvas.drawPath(topPath, fillPaint);
    canvas.drawPath(topPath, strokePaint);
    
    final iconData = _cropIcons[zone.layer] ?? _cropIcons[zone.cropName] ?? Icons.help_outline;

    final iconPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(iconData.codePoint),
        style: TextStyle(
          fontSize: 18,
          fontFamily: iconData.fontFamily ?? 'MaterialIcons',
          package: iconData.fontPackage,
          color: Colors.white.withOpacity(0.9),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    iconPainter.layout();

    final textPainter = TextPainter(
      text: TextSpan(
        text: ' ${zone.cropName}',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final totalWidth = iconPainter.width + textPainter.width;
    final iconOffset = rect.center - Offset(totalWidth / 2, iconPainter.height / 2);
    iconPainter.paint(canvas, iconOffset);
    
    final textOffset = iconOffset + Offset(iconPainter.width, (iconPainter.height - textPainter.height) / 2);
    textPainter.paint(canvas, textOffset);
  }

  @override
  bool shouldRepaint(covariant FarmPainter oldDelegate) {
    return true;
  }
}