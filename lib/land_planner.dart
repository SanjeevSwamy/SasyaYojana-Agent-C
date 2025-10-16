import 'crop_predictor.dart';

class LayoutZone {
  final String cropName;
  final String layer;           // "Tree", "Mid", "Vine", "Ground", "Buffer"
  final String arrangement;     // "Perimeter", "Contour Row", "Strip Cropping", "Alley", "Infill"
  final double rowSpacingM;
  final double plantSpacingM;
  final String notes;

  LayoutZone({
    required this.cropName,
    required this.layer,
    required this.arrangement,
    required this.rowSpacingM,
    required this.plantSpacingM,
    required this.notes,
  });
}

const _layerMeta = {
  'Tree':     {'row': 8.0,  'plant': 8.0,  'arrangement': 'Contour Row/Main Row'},
  'Mid':      {'row': 3.0,  'plant': 2.0,  'arrangement': 'Alley/Between Trees'},
  'Vine':     {'row': 2.0,  'plant': 1.0,  'arrangement': 'Trellis/Edge'},
  'Ground':   {'row': 0.5,  'plant': 0.3,  'arrangement': 'Infill/Strip'},
  'Buffer':   {'row': 12.0, 'plant': 10.0, 'arrangement': 'Windbreak/Conservation'},
};

const _cropToLayer = {
  'coconut': 'Tree', 'mango': 'Tree', 'apple': 'Tree', 'orange': 'Tree', 'pomegranate': 'Tree',
  'banana': 'Mid', 'papaya': 'Mid', 'guava': 'Mid',
  'grapes': 'Vine', 'watermelon': 'Vine', 'muskmelon': 'Vine',
  'coffee': 'Ground', 'brinjal': 'Ground', 'potato': 'Ground', 'beans': 'Ground', 'cowpea': 'Ground', 
  'coriander': 'Ground', 'mungbean': 'Ground', 'lentil': 'Ground',
  'cotton': 'Buffer', 'jute': 'Buffer',
};

List<LayoutZone> generateLayoutPlan({
  required List<Prediction> predictions,
  required double landAreaAcres,
  required double rainfallMM,
  bool enableMultilayer = true,
  int nWindbreakTrees = 2,
}) {
  final topCrops = predictions.where((p) => p.probability > 0.05).map((p) => p.cropName).toList();

  List<LayoutZone> layout = [];
  if (nWindbreakTrees > 0) {
    layout.add(LayoutZone(
      cropName: "Windbreak/Buffer",
      layer: "Buffer",
      arrangement: "Perimeter",
      rowSpacingM: _layerMeta['Buffer']!['row'] as double,
      plantSpacingM: _layerMeta['Buffer']!['plant'] as double,
      notes: "Plant tall wind-tolerant trees (cotton/jute/moringa) on field boundaries for rainfall capture, erosion control.",
    ));
  }

  for (final crop in topCrops) {
    final layer = _cropToLayer[crop.toLowerCase()] ?? "Ground";
    final meta = _layerMeta[layer]!;

    String arrangement = meta['arrangement'].toString();
    String notes = "";

    if (layer == "Tree") {
      arrangement += rainfallMM >= 800 ? " (Contour/Row)" : " (Pit basin for dryland)";
      notes = "Main rows every ${meta['row']}m, trees every ${meta['plant']}m. ";
      notes += rainfallMM >= 800
          ? "Contour planting for rainfall retention, mulch recommended."
          : "Add water basin/mulch for drought moderation.";
    } else if (layer == "Mid") {
      notes = "Grow in strips/alleys between tree rows. Avoid heavy shade, best when close to buffer rows.";
    } else if (layer == "Vine") {
      notes = "Trellis between rows, use furrows/ridges if soil is heavy.";
    } else if (layer == "Ground") {
      notes = "Plant in strips or as intercrop between rows. Broadcast in furrows/ridges to catch rainfall.";
    } else if (layer == "Buffer") {
      notes = "Edge/strip or perimeter for wind/rain conservation.";
    }

    layout.add(LayoutZone(
      cropName: crop,
      layer: layer,
      arrangement: arrangement,
      rowSpacingM: meta['row'] as double,
      plantSpacingM: meta['plant'] as double,
      notes: notes,
    ));
  }

  if (enableMultilayer && layout.any((zone) => zone.layer == "Tree")) {
    layout.add(LayoutZone(
      cropName: "Multilayer System",
      layer: "Note",
      arrangement: "System Tip",
      rowSpacingM: 0,
      plantSpacingM: 0,
      notes: "Main rows: tall fruits/nuts on contour. Alleys: banana/papaya or legume crops. Ground/intercrop: beans, leafy, root crops. Edge: Windbreak/buffer crops.",
    ));
  }
  if (rainfallMM < 600) {
    layout.add(LayoutZone(
      cropName: "Dryland Rain Tip",
      layer: "Note",
      arrangement: "Rainwater Maximization",
      rowSpacingM: 0, plantSpacingM: 0,
      notes: "For dry/rainfed: Use furrow beds, scooping, contour strips for max rain retention.",
    ));
  } else if (rainfallMM > 1200) {
    layout.add(LayoutZone(
      cropName: "Rainwater Management",
      layer: "Note",
      arrangement: "High Rainfall",
      rowSpacingM: 0, plantSpacingM: 0,
      notes: "High rainfall: use mulch, raised beds to prevent waterlogging; broad-bed-furrow system recommended.",
    ));
  }

  return layout;
}
