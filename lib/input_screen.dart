import 'package:flutter/cupertino.dart';
import 'crop_predictor.dart';
import 'recommendation_screen.dart';

class InputScreen extends StatefulWidget {
  final CropPredictor predictor;
  const InputScreen({Key? key, required this.predictor}) : super(key: key);

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final nC = TextEditingController(),
      pC = TextEditingController(),
      kC = TextEditingController(),
      tempC = TextEditingController(),
      humC = TextEditingController(),
      phC = TextEditingController(),
      rainC = TextEditingController(),
      areaC = TextEditingController();

  bool loading = false;

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(
          middle: Text('Soil & Climate Inputs'),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const SizedBox(height: 8),
              ..._formSection('Soil Nutrients', [
                _field('Nitrogen (N)', 'kg/ha', '0–140', nC,
                    'Check soil test results or district agri lab reports.'),
                _field('Phosphorus (P)', 'kg/ha', '5–145', pC,
                    'Found in soil test kit results; affects root growth.'),
                _field('Potassium (K)', 'kg/ha', '5–205', kC,
                    'Measured in soil test; improves drought resistance.')
              ]),
              ..._formSection('Climate', [
                _field('Temperature', '°C', '8–43', tempC,
                    'Use a digital thermometer or weather app average.'),
                _field('Humidity', '%', '14–100', humC,
                    'Check from local weather station or app.'),
                _field('Rainfall', 'mm', '20–300', rainC,
                    'Use rainfall records from IMD or local reports.')
              ]),
              ..._formSection('Soil Properties', [
                _field('pH Level', '', '3.5–9.9', phC,
                    'Get from soil test kits or agriculture extension centre.')
              ]),
              ..._formSection('Land Details', [
                _field('Land Area', 'acres', 'e.g. 2.5', areaC,
                    'Measure using land documents or GPS field area apps.')
              ]),
              const SizedBox(height: 22),
              CupertinoButton.filled(
                borderRadius: BorderRadius.circular(12),
                child: loading
                    ? const CupertinoActivityIndicator()
                    : const Text('Get Recommendations',
                        style: TextStyle(fontSize: 18)),
                onPressed: loading
                    ? null
                    : () async {
                        setState(() => loading = true);
                        try {
                          final preds = widget.predictor.predict(
                            n: double.parse(nC.text),
                            p: double.parse(pC.text),
                            k: double.parse(kC.text),
                            temperature: double.parse(tempC.text),
                            humidity: double.parse(humC.text),
                            ph: double.parse(phC.text),
                            rainfall: double.parse(rainC.text),
                            topK: 5,
                          );
                          final area = double.parse(areaC.text);
                          Navigator.of(context).push(CupertinoPageRoute(
                            builder: (context) => RecommendationsScreen(
                              predictions: preds,
                              landArea: area,
                              predictor: widget.predictor,
                            ),
                          ));
                        } catch (e) {
                          showCupertinoDialog(
                              context: context,
                              builder: (c) => CupertinoAlertDialog(
                                    title: const Text('Invalid Input'),
                                    content: const Text(
                                        'Please check your values and try again.'),
                                    actions: [
                                      CupertinoDialogAction(
                                          child: const Text('OK'),
                                          onPressed: () =>
                                              Navigator.pop(context))
                                    ],
                                  ));
                        } finally {
                          setState(() => loading = false);
                        }
                      },
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      );

  List<Widget> _formSection(String title, List<Widget> fields) => [
        Padding(
          padding: const EdgeInsets.only(left: 8, top: 14, bottom: 8),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        Container(
          decoration: BoxDecoration(
              color: CupertinoColors.systemGrey6,
              borderRadius: BorderRadius.circular(14)),
          child: Column(children: fields),
        ),
      ];

  Widget _field(String label, String suffix, String hint,
      TextEditingController controller, String helpText) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
              flex: 3,
              child: Row(
                children: [
                  Flexible(
                      child: Text(label,
                          style: const TextStyle(fontSize: 16),
                          overflow: TextOverflow.ellipsis)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Icon(CupertinoIcons.info_circle_fill,
                        size: 18, color: CupertinoColors.systemGrey),
                    onPressed: () => _showHelp(helpText, label),
                  ),
                ],
              )),
          Expanded(
            flex: 2,
            child: CupertinoTextField(
              controller: controller,
              placeholder: hint,
              suffix: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(suffix,
                      style: const TextStyle(fontSize: 14))),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.right,
              decoration: BoxDecoration(
                  border: Border.all(color: CupertinoColors.systemGrey4),
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelp(String text, String title) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(title,
            style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        message: Text(text, style: const TextStyle(fontSize: 15)),
        actions: [
          CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'))
        ],
      ),
    );
  }
}
