import 'dart:math';
import 'package:farmy/land_planner.dart'; // Make sure this path is correct for your project
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// ✨ FIX: Global definitions for colors and icons so all widgets can access them.
const Map<String, IconData> _cropIcons = {
  'Buffer': Icons.park,
  'Tree': CupertinoIcons.tree,
  'Mid': Icons.grain,
  'Vine': Icons.wine_bar,
  'Ground': Icons.grass,
  'Note': Icons.info_outline,
  'Mango': Icons.eco,
  'Grape': Icons.grain,
};

final Map<String, Color> _layerColors = {
  'Buffer': Colors.brown.shade400,
  'Tree': Colors.green.shade800,
  'Mid': Colors.orange.shade500,
  'Vine': Colors.purple.shade400,
  'Ground': Colors.lightGreen.shade500,
  'Note': Colors.blue.shade200,
};


class VisualLandLayoutScreen extends StatefulWidget {
  final List<LayoutZone> layoutPlan;
  final double landAreaAcres;

  const VisualLandLayoutScreen({
    Key? key,
    required this.layoutPlan,
    required this.landAreaAcres,
  }) : super(key: key);

  @override
  State<VisualLandLayoutScreen> createState() => _VisualLandLayoutScreenState();
}

class _VisualLandLayoutScreenState extends State<VisualLandLayoutScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showZoneDetails(BuildContext context, LayoutZone zone) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          decoration: BoxDecoration(
            color: _layerColors[zone.layer]?.withOpacity(0.98) ?? Colors.grey.shade800,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5)
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(zone.cropName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              Text('Layer: ${zone.layer} | Arrangement: ${zone.arrangement}', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9))),
              if (zone.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(zone.notes, style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.9), fontStyle: FontStyle.italic)),
              ]
            ],
          ),
        ),
      ),
    );
  }

// Replace the entire build method in _VisualLandLayoutScreenState with this one.

 // Replace the entire build method in _VisualLandLayoutScreenState with this one.

  @override
  Widget build(BuildContext context) {
    final double plotWidth = 300;
    final double plotHeight = (widget.landAreaAcres * 60).clamp(150, 400);

    final allLayers = widget.layoutPlan.where((z) => z.layer != 'Note').toList();
    final LayoutZone? bufferZone = allLayers.where((zone) => zone.layer == 'Buffer').firstOrNull;
    final innerCrops = allLayers.where((zone) => zone.layer != 'Buffer').toList();

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Visual Land Layout'),
        backgroundColor: Color.fromARGB(255, 255, 255, 255),
        border: null,
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.fromARGB(255, 255, 255, 255), Color.fromARGB(255, 255, 255, 255)],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Text(
                '${widget.landAreaAcres.toStringAsFixed(2)} Acre Plot',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue.shade900.withOpacity(0.9)),
              ),
              const SizedBox(height: 15),
              Container(
                width: plotWidth,
                height: plotHeight,
                decoration: BoxDecoration(
                  color: Colors.brown.shade900,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: -5,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Stack(
                  children: [
                    if (bufferZone != null)
                      _buildBoundaryFrame(bufferZone, context, plotWidth, plotHeight),

                    // ✨ Wrap in a Center widget to ensure perfect alignment
                    Center(
                      child: Padding(
padding: const EdgeInsets.symmetric(horizontal: 23.0, vertical: 30.0),

                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: innerCrops
                                .map((band) => _visualBand(
                                      band: band,
                                      context: context,
                                    ))
                                .toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    const Text(
                      "Recommended Crop Plan",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54)
                    ),
                    const SizedBox(height: 10),
                    ...widget.layoutPlan
                        .where((zone) => zone.layer != 'Note')
                        .map((zone) => _legendItem(zone)),
                    if (widget.layoutPlan.any((zone) => zone.layer == 'Note')) ...[
                      const SizedBox(height: 24),
                      const Text(
                        "General Recommendations",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black54)
                      ),
                      const SizedBox(height: 10),
                      ...widget.layoutPlan
                          .where((zone) => zone.layer == 'Note')
                          .map((zone) => _legendItem(zone)),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✨ NEW helper widget to create the boundary frame
// Replace your old _buildBoundaryFrame widget with this new one.

  Widget _buildBoundaryFrame(LayoutZone bufferZone, BuildContext context, double width, double height) {
    final color = _layerColors[bufferZone.layer] ?? Colors.grey;
    final iconData = _cropIcons[bufferZone.layer] ?? Icons.park;
    const double iconSize = 20.0;
    const int horizontalTrees = 4; // Number of trees on top/bottom
    const int verticalTrees = 4;   // Number of trees on left/right

    List<Widget> buildTrees() {
      List<Widget> trees = [];

      // Top and Bottom Edges
      for (int i = 0; i < horizontalTrees; i++) {
        final leftPos = (i / (horizontalTrees - 1)) * (width - iconSize);
        // Add top tree
        trees.add(_animatedTree(iconData, index: i, top: 2, left: leftPos));
        // Add bottom tree
        trees.add(_animatedTree(iconData, index: i + horizontalTrees, bottom: 2, left: leftPos));
      }

      // Left and Right Edges (skip corners to avoid overlap)
      for (int i = 1; i < verticalTrees - 1; i++) {
        final topPos = (i / (verticalTrees - 1)) * (height - iconSize);
        // Add left tree
        trees.add(_animatedTree(iconData, index: i + (horizontalTrees * 2), top: topPos, left: 2));
        // Add right tree
        trees.add(_animatedTree(iconData, index: i + (horizontalTrees * 2) + verticalTrees, top: topPos, right: 2));
      }
      return trees;
    }

    return GestureDetector(
      onTap: () => _showZoneDetails(context, bufferZone),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [color, Color.lerp(color, Colors.white, 0.15)!],
            ),
          ),
          child: TextureOverlay(
            child: Stack(
              children: buildTrees(),
            ),
          ),
        ),
      ),
    );
  }

  // ✨ NEW helper widget for a single animated tree to keep the code clean
  Widget _animatedTree(IconData iconData, {required int index, double? top, double? bottom, double? left, double? right}) {
    final sway = sin(_animationController.value * 2 * pi + (index * pi / 8)) * 3;

    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.translate(
        offset: Offset(0, sway),
        child: Icon(iconData, color: Colors.white, size: 20,
          shadows: [Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 4)],
        ),
      ),
    );
  }

  Widget _visualBand({ required LayoutZone band, required BuildContext context }) {
    final color = _layerColors[band.layer] ?? Colors.grey;
    final iconData = _cropIcons[band.layer] ?? _cropIcons[band.cropName] ?? Icons.help_outline;

    return Expanded(
      child: GestureDetector(
        onTap: () => _showZoneDetails(context, band),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [color, Color.lerp(color, Colors.white, 0.15)!],
            ),
            border: Border(
              bottom: BorderSide(color: Colors.black.withOpacity(0.3), width: 0.5),
            )
          ),
          child: TextureOverlay(
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final sway = sin(_animationController.value * 2 * pi + (index * pi / 3)) * 3;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Transform.translate(
                      offset: Offset(0, sway),
                      child: Icon(iconData, color: Colors.white, size: 22,
                        shadows: [
                          Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 4)
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _legendItem(LayoutZone zone) {
    final color = _layerColors[zone.layer] ?? Colors.grey[200]!;
    final iconData = _cropIcons[zone.layer] ?? _cropIcons[zone.cropName] ?? Icons.help_outline;

    if (zone.layer == 'Note') {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200)
        ),
        child: Row(
          children: [
            Icon(Icons.tips_and_updates_outlined, color: Colors.blue.shade700, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(zone.cropName, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade900)),
                  const SizedBox(height: 4),
                  Text(zone.notes, style: TextStyle(color: Colors.black.withOpacity(0.7), height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(backgroundColor: color, child: Icon(iconData, color: Colors.white, size: 20)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(zone.cropName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Text(zone.arrangement, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ],
            ),
            if (zone.rowSpacingM > 0 && zone.plantSpacingM > 0) ...[
              const Divider(height: 20, thickness: 0.5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _spacingDetail(
  icon: CupertinoIcons.arrow_left_right, // Correct icon name
  value: "${zone.rowSpacingM}m",
  label: "Between Rows"
),
                  _spacingDetail(
                    icon: CupertinoIcons.smallcircle_fill_circle,
                    value: "${zone.plantSpacingM}m",
                    label: "Between Plants"
                  ),
                ],
              ),
            ],
            if (zone.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  zone.notes,
                  style: TextStyle(color: Colors.black.withOpacity(0.7), fontSize: 13, height: 1.4)
                ),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _spacingDetail({required IconData icon, required String value, required String label}) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey.shade700, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }
}

class TextureOverlay extends StatelessWidget {
  final Widget child;
  const TextureOverlay({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TexturePainter(),
      child: child,
    );
  }
}

class _TexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.04)
      ..strokeWidth = 1.5;

    for (double i = -size.height; i < size.width; i += 8) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}