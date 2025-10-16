import 'crop_predictor.dart';

class CropAllocation {
  final String cropName;
  final double probability;
  final double allocatedArea;
  final double pricePerKg;
  final double expectedYield;
  final double expectedRevenue;

  CropAllocation({
    required this.cropName,
    required this.probability,
    required this.allocatedArea,
    required this.pricePerKg,
    required this.expectedYield,
    required this.expectedRevenue,
  });
}

class CropOptimizer {
  // Simplified greedy allocation for multi-cropping
  // Replace in crop_optimizer.dart
static List<CropAllocation> smartProportionalAllocation({
  required List<Prediction> predictions,
  required Map<String, double> cropPrices,
  required double totalLand,
  double minThreshold = 0.05,
}) {
  final yields = _getYieldEstimates();
  // Only crops above threshold and with price entered
  final viable = predictions
      .where((p) => p.probability >= minThreshold && cropPrices.containsKey(p.cropName))
      .toList();

  if (viable.isEmpty) return [];

  // Compute "profit score" = suitability × price × yield
  final scores = viable.map((pred) {
    final price = cropPrices[pred.cropName] ?? 0.0;
    final yield = yields[pred.cropName] ?? 1000.0;
    return pred.probability * price * yield;
  }).toList();

  final totalScore = scores.reduce((a, b) => a + b);
  // Proportional allocation
  List<CropAllocation> allocations = [];
  for (int i = 0; i < viable.length; ++i) {
    final crop = viable[i];
    final score = scores[i];
    final allocatedArea = totalScore > 0 ? (score / totalScore) * totalLand : 0.0;
    final yieldEstimate = yields[crop.cropName] ?? 1000.0;
    final price = cropPrices[crop.cropName] ?? 0.0;
    final expectedYield = allocatedArea * yieldEstimate;
    final expectedRevenue = expectedYield * price;
    if (allocatedArea > 0.01) {
      allocations.add(CropAllocation(
        cropName: crop.cropName,
        probability: crop.probability,
        allocatedArea: allocatedArea,
        pricePerKg: price,
        expectedYield: expectedYield,
        expectedRevenue: expectedRevenue,
      ));
    }
  }
  return allocations;
}

  static Map<String, double> _getYieldEstimates() => {
    'rice': 2000, 'wheat': 1500, 'cotton': 800, 'maize': 2500, 'sugarcane': 30000,
    'chickpea': 800, 'kidneybeans': 700, 'pigeonpeas': 600, 'mothbeans': 500,
    'mungbean': 600, 'blackgram': 550, 'lentil': 650, 'pomegranate': 5000,
    'banana': 15000, 'mango': 4000, 'grapes': 6000, 'watermelon': 10000,
    'muskmelon': 8000, 'apple': 5000, 'orange': 6000, 'papaya': 12000,
    'coconut': 3000, 'jute': 1200, 'coffee': 800,
  };
}

// ignore: unused_element
class _CropScore {
  final Prediction prediction;
  final double score;
  final double yield;
  final double price;
  _CropScore({required this.prediction, required this.score, required this.yield, required this.price});
}
