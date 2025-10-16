import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Prediction result for a crop
class Prediction {
  final String cropName;
  final double probability;
  Prediction({required this.cropName, required this.probability});
  @override
  String toString() => '$cropName: ${(probability * 100).toStringAsFixed(1)}%';
}

/// Decision tree node for RandomForest
class TreeNode {
  final int id;
  final int feature;
  final double threshold;
  final int leftChild;
  final int rightChild;
  final List<double> value;
  final int nSamples;
  TreeNode({
    required this.id,
    required this.feature,
    required this.threshold,
    required this.leftChild,
    required this.rightChild,
    required this.value,
    required this.nSamples,
  });
  factory TreeNode.fromJson(Map<String, dynamic> json) {
    return TreeNode(
      id: json['id'],
      feature: json['feature'],
      threshold: json['threshold'].toDouble(),
      leftChild: json['left_child'],
      rightChild: json['right_child'],
      value: (json['value'] as List).map((e) => (e as num).toDouble()).toList(),
      nSamples: json['n_samples'],
    );
  }
  bool isLeaf() => leftChild == -1;
}

/// Decision tree structure for RandomForest
class DecisionTree {
  final int treeId;
  final List<TreeNode> nodes;
  final int nClasses;
  DecisionTree({
    required this.treeId,
    required this.nodes,
    required this.nClasses,
  });
  factory DecisionTree.fromJson(Map<String, dynamic> json) {
    return DecisionTree(
      treeId: json['tree_id'],
      nodes: (json['nodes'] as List).map((n) => TreeNode.fromJson(n)).toList(),
      nClasses: json['n_classes'],
    );
  }
  List<double> predict(List<double> features) {
    TreeNode currentNode = nodes[0];
    while (!currentNode.isLeaf()) {
      double featureValue = features[currentNode.feature];
      if (featureValue <= currentNode.threshold) {
        currentNode = nodes[currentNode.leftChild];
      } else {
        currentNode = nodes[currentNode.rightChild];
      }
    }
    // Normalize leaf values to probabilities
    double total = currentNode.value.reduce((a, b) => a + b);
    return currentNode.value.map((v) => v / total).toList();
  }
}

/// Main RandomForest crop prediction class for Dart
class CropPredictor {
  List<DecisionTree> _trees = [];
  List<double> _scalerMean = [];
  List<double> _scalerScale = [];
  List<String> _classNames = [];
  int _nFeatures = 0;
  int _nClasses = 0;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  List<String> get cropNames => _classNames;

  Future<void> loadModel() async {
    // Load RandomForest trees
    final modelJson = await rootBundle.loadString('assets/flutter_models/model.json');
    final modelData = json.decode(modelJson);

    _nFeatures = (modelData['n_features'] as num).toInt();
    _nClasses = (modelData['n_classes'] as num).toInt();
    _trees = (modelData['trees'] as List)
        .map((t) => DecisionTree.fromJson(t as Map<String, dynamic>))
        .toList();

    // Load scaler parameters
    final scalerJson = await rootBundle.loadString('assets/flutter_models/scaler.json');
    final scalerData = json.decode(scalerJson);

    // Safely cast list of dynamic (json) to List<double>
    _scalerMean = (scalerData['mean'] as List).map((e) => (e as num).toDouble()).toList();
    _scalerScale = (scalerData['scale'] as List).map((e) => (e as num).toDouble()).toList();

    // Load label mapping
    final labelsJson = await rootBundle.loadString('assets/flutter_models/labels.json');
    final labelsData = json.decode(labelsJson);
    _classNames = (labelsData['classes'] as List).map((e) => e.toString()).toList();

    _isLoaded = true;
    print('✓ Model loaded: ${_trees.length} trees, $_nFeatures features, $_nClasses classes');
    print('  Crops: ${_classNames.join(", ")}');
  }

  List<double> _scaleFeatures(List<double> features) {
    if (features.length != _nFeatures) {
      throw ArgumentError('Expected $_nFeatures features, got ${features.length}');
    }
    List<double> scaled = [];
    for (int i = 0; i < features.length; i++) {
      scaled.add((features[i] - _scalerMean[i]) / _scalerScale[i]);
    }
    return scaled;
  }

  List<Prediction> predict({
    required double n,
    required double p,
    required double k,
    required double temperature,
    required double humidity,
    required double ph,
    required double rainfall,
    int topK = 5,
  }) {
    if (!_isLoaded) throw StateError('Model not loaded. Call loadModel() first.');
    List<double> features = [n, p, k, temperature, humidity, ph, rainfall];
    List<double> scaledFeatures = _scaleFeatures(features);

    // Aggregate predictions from all trees
    List<double> classProbabilities = List.filled(_nClasses, 0.0);
    for (var tree in _trees) {
      List<double> treePrediction = tree.predict(scaledFeatures);
      for (int i = 0; i < _nClasses; i++) {
        classProbabilities[i] += treePrediction[i];
      }
    }
    for (int i = 0; i < _nClasses; i++) {
      classProbabilities[i] /= _trees.length;
    }
    List<Prediction> predictions = [];
    for (int i = 0; i < _nClasses; i++) {
      predictions.add(Prediction(
        cropName: _classNames[i],
        probability: classProbabilities[i],
      ));
    }
    predictions.sort((a, b) => b.probability.compareTo(a.probability));
    return predictions.take(topK).toList();
  }

  // Optional: Validate Python vs Dart predictions using sample_inputs.json
  Future<void> validateAgainstSamples() async {
    final samplesJson = await rootBundle.loadString('assets/flutter_models/sample_inputs.json');
    final samples = json.decode(samplesJson) as List;
    print('\n=== Validation Results ===');
    for (var sample in samples) {
      print('\n${sample['name']}:');
      final predictions = predict(
        n: (sample['N'] as num).toDouble(),
        p: (sample['P'] as num).toDouble(),
        k: (sample['K'] as num).toDouble(),
        temperature: (sample['temperature'] as num).toDouble(),
        humidity: (sample['humidity'] as num).toDouble(),
        ph: (sample['ph'] as num).toDouble(),
        rainfall: (sample['rainfall'] as num).toDouble(),
        topK: 3,
      );
      print('  Expected: ${sample['expected_prediction']}');
      print('  Dart Predictions:');
      for (var pred in predictions) {
        print('    ${pred.cropName}: ${(pred.probability * 100).toStringAsFixed(2)}%');
      }
    }
  }
}
