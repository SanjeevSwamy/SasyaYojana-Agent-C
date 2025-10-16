import 'package:flutter/cupertino.dart';
import '../crop_predictor.dart';
import 'profit_screen.dart';

class CropSelectionScreen extends StatefulWidget {
  final List<Prediction> predictions;
  final double landArea;
  final CropPredictor predictor;
  const CropSelectionScreen({Key? key, required this.predictions, required this.landArea, required this.predictor}) : super(key: key);

  @override
  State<CropSelectionScreen> createState() => _CropSelectionScreenState();
}

class _CropSelectionScreenState extends State<CropSelectionScreen> {
  Set<String> selectedCrops = {};

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text('Select Crops')),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Recommended Crops', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...widget.predictions.map((pred) => _cropCheckbox(pred)).toList(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: CupertinoButton.filled(
              child: const Text('Estimate Profit for Selected'),
              onPressed: selectedCrops.isEmpty
                  ? null
                  : () {
                      final selectedPreds = widget.predictions.where((p) => selectedCrops.contains(p.cropName)).toList();
                      Navigator.of(context).push(CupertinoPageRoute(
                        builder: (context) => ProfitScreen(
                          predictions: selectedPreds,
                          landArea: widget.landArea,
                        ),
                      ));
                    },
            ),
          ),
        ],
      ),
    );
  }

  Widget _cropCheckbox(Prediction pred) => CupertinoListTile(
    title: Text(pred.cropName),
    trailing: CupertinoSwitch(
      value: selectedCrops.contains(pred.cropName),
      onChanged: (selected) {
        setState(() {
          if (selected) selectedCrops.add(pred.cropName);
          else selectedCrops.remove(pred.cropName);
        });
      },
    ),
    subtitle: Text('${(pred.probability * 100).toStringAsFixed(1)}% match'),
  );
}

// Helper for CupertinoListTile component if needed, or use a ListTile instead for Material.
class CupertinoListTile extends StatelessWidget {
  final Widget title;
  final Widget trailing;
  final Widget? subtitle;
  const CupertinoListTile({required this.title, required this.trailing, this.subtitle});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          title,
          if (subtitle != null) subtitle!,
        ])),
        trailing,
      ],
    ),
  );
}
