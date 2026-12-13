import 'package:flutter_test/flutter_test.dart';
import 'package:d_plan/main.dart';

void main() {
  testWidgets('D-Plan berhasil ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(const DPlanApp());

    expect(find.byType(DPlanApp), findsOneWidget);
  });
}
