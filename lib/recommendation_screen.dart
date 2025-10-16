import 'package:flutter/cupertino.dart';
import '../crop_predictor.dart';
import 'profit_screen.dart';

class RecommendationsScreen extends StatelessWidget {
  final List<Prediction> predictions;
  final double landArea;
  final CropPredictor predictor;
  const RecommendationsScreen({Key? key, required this.predictions, required this.landArea, required this.predictor}) : super(key: key);

  String _icon(String crop) =>
    {
      'rice': '🌾', 'maize': '🌽', 'banana': '🍌', 'apple': '🍎', 'mango': '🥭',
      'grapes': '🍇', 'watermelon': '🍉', 'cotton': '🌿', 'pomegranate': '🍎', 'coffee': '☕'
    }[crop.toLowerCase()] ?? '🌱';

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    navigationBar: const CupertinoNavigationBar(middle: Text('Crop Recommendations')),
    child: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _best(predictions.first),
                const SizedBox(height: 24),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('Alternative Crops', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                ...predictions.skip(1).map(_card).toList(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: CupertinoButton.filled(
              child: const Text('Add Prices for Profit Estimation', style: TextStyle(fontSize: 17)),
              onPressed: () => Navigator.of(context).push(CupertinoPageRoute(
                builder: (context) => ProfitScreen(predictions: predictions, landArea: landArea),
              )),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _best(Prediction pred) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF007AFF), Color(0xFF5AC8FA)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(color: Color(0xFF007AFF).withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 8)),
      ],
    ),
    child: Column(
      children: [
        Text(_icon(pred.cropName), style: const TextStyle(fontSize: 64)),
        const SizedBox(height: 12),
        const Text('Best Recommendation', style: TextStyle(color: CupertinoColors.white, fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Text(pred.cropName.toUpperCase(), style: const TextStyle(color: CupertinoColors.white, fontSize: 32, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: CupertinoColors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(20)),
          child: Text('${(pred.probability * 100).toStringAsFixed(1)}% Match', style: const TextStyle(color: CupertinoColors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );

  Widget _card(Prediction pred) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: CupertinoColors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: CupertinoColors.systemGrey.withOpacity(0.10), blurRadius: 8, offset: const Offset(0, 2))],
    ),
    child: Row(
      children: [
        Text(_icon(pred.cropName), style: const TextStyle(fontSize: 38)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pred.cropName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Stack(
                children: [
                  Container(height: 8, decoration: BoxDecoration(color: CupertinoColors.systemGrey5, borderRadius: BorderRadius.circular(4))),
                  FractionallySizedBox(
                    widthFactor: pred.probability,
                    child: Container(height: 8, decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF34C759), Color(0xFF30D158)]),
                      borderRadius: BorderRadius.circular(4),
                    )),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text('${(pred.probability * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF34C759))),
      ],
    ),
  );
}
