import 'package:farmy/land_planner.dart';
import 'package:farmy/landlayout_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../crop_predictor.dart';
import '../crop_optimizer.dart';

class ProfitScreen extends StatefulWidget {
  final List<Prediction> predictions;
  final double landArea;
  const ProfitScreen({
    Key? key,
    required this.predictions,
    required this.landArea,
  }) : super(key: key);

  @override
  State<ProfitScreen> createState() => _ProfitScreenState();
}

class _ProfitScreenState extends State<ProfitScreen> {
  final Map<String, TextEditingController> _priceControllers = {};
  List<CropAllocation>? _allocations;
  bool _isCalculated = false;
  double _rainfallMM = 900; // Default or set via user input if desired

  @override
  void initState() {
    super.initState();
    for (var pred in widget.predictions) {
      _priceControllers[pred.cropName] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _priceControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  void _calculateProfit() {
    Map<String, double> cropPrices = {};
    _priceControllers.forEach((crop, controller) {
      if (controller.text.isNotEmpty) {
        cropPrices[crop] = double.tryParse(controller.text) ?? 0.0;
      }
    });

    if (cropPrices.isEmpty) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('No Prices Entered'),
          content: const Text('Please enter at least one crop price.'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    // NOTE: Make sure your optimizer is calculating PROFIT if you have costs
    final allocations = CropOptimizer.smartProportionalAllocation(
      predictions: widget.predictions,
      cropPrices: cropPrices,
      totalLand: widget.landArea,
      minThreshold: 0.05,
    );

    setState(() {
      _allocations = allocations;
      _isCalculated = true;
    });
  }

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(
          middle: Text('Profit Estimation'),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (!_isCalculated) ...[
                      const Text('Enter Market Prices',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('Enter current market prices (₹/kg) for crops',
                          style: TextStyle(
                              fontSize: 16,
                              color: CupertinoColors.secondaryLabel)),
                      const SizedBox(height: 24),
                      ...widget.predictions
                          .map((pred) => _buildPriceInput(pred)),
                    ] else ...[
                      _buildAllocationResults(),
                    ],
                  ],
                ),
              ),

              // --- Button to trigger the calculation ---
              if (!_isCalculated)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: CupertinoButton.filled(
                    onPressed: _calculateProfit,
                    child: const Text('Calculate Optimal Allocation'),
                  ),
                ),
              
              // --- Buttons to navigate after calculation ---
              if (_isCalculated)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      // Button 1: To the 2D Visualizer
                      Expanded(
                        child: CupertinoButton.filled(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: const Text('View 2D Plan'),
                          onPressed: () {
                            final layoutPlan = generateLayoutPlan(
                              predictions: widget.predictions,
                              landAreaAcres: widget.landArea,
                              rainfallMM: _rainfallMM,
                              enableMultilayer: true,
                            );
                            Navigator.of(context).push(CupertinoPageRoute(
                              builder: (context) => VisualLandLayoutScreen(
                                layoutPlan: layoutPlan,
                                landAreaAcres: widget.landArea,
                              ),
                            ));
                          },
                        ),
                      ),
                      // Button 2: To the new 3D Editor
                      
                    ],
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _buildPriceInput(Prediction pred) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: CupertinoColors.systemGrey.withOpacity(0.10),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(pred.cropName,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              flex: 1,
              child: CupertinoTextField(
                controller: _priceControllers[pred.cropName],
                placeholder: '₹/kg',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.right,
                decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.systemGrey4),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildAllocationResults() {
    if (_allocations == null || _allocations!.isEmpty) {
      return const Center(
        child: Text('No viable allocation found'),
      );
    }

    double totalRevenue = _allocations!.fold(
      0,
      (sum, alloc) => sum + alloc.expectedRevenue,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF34C759), Color(0xFF30D158)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Text('Expected Total Revenue',
                  style: TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Text('₹${totalRevenue.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Recommended Allocation',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ..._allocations!.map((alloc) => _buildAllocationCard(alloc)),
      ],
    );
  }

  Widget _buildAllocationCard(CropAllocation alloc) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: CupertinoColors.systemGrey.withOpacity(0.10),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(alloc.cropName,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF34C759).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${alloc.allocatedArea.toStringAsFixed(1)} acres',
                      style: const TextStyle(
                          color: Color(0xFF34C759),
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Suitability',
                '${(alloc.probability * 100).toStringAsFixed(0)}%'),
            _buildInfoRow('Expected Yield',
                '${alloc.expectedYield.toStringAsFixed(0)} kg'),
            _buildInfoRow(
                'Market Price', '₹${alloc.pricePerKg.toStringAsFixed(0)}/kg'),
            const Divider(height: 24),
            _buildInfoRow('Expected Revenue',
                '₹${alloc.expectedRevenue.toStringAsFixed(0)}',
                isHighlight: true),
          ],
        ),
      );

  Widget _buildInfoRow(String label, String value,
          {bool isHighlight = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                  fontSize: isHighlight ? 17 : 15,
                  color: CupertinoColors.secondaryLabel,
                  fontWeight:
                      isHighlight ? FontWeight.w600 : FontWeight.normal,
                )),
            Text(value,
                style: TextStyle(
                  fontSize: isHighlight ? 18 : 15,
                  fontWeight: isHighlight
                      ? FontWeight.bold
                      : FontWeight.w600,
                  color: isHighlight
                      ? const Color(0xFF34C759)
                      : CupertinoColors.label,
                )),
          ],
        ),
      );
}