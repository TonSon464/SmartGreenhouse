import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_greenhouse/widgets/metric_card.dart';

void main() {
  testWidgets('MetricCard shows label, value and unit', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: MetricCard(
              icon: Icons.water_drop,
              label: 'Soil moisture',
              value: '42',
              unit: '%',
              color: Colors.blue,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Soil moisture'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
  });
}
