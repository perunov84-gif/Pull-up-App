import 'package:flutter_test/flutter_test.dart';
import 'package:pull_up_app/main.dart';

void main() {
  testWidgets('App renders HomeShell with navigation bar and Hang tab', (WidgetTester tester) async {
    await tester.pumpWidget(const PullUpApp());
    expect(find.text('НАЧАТЬ'), findsOneWidget);
    expect(find.text('ГОТОВ К ВИСУ'), findsOneWidget);
    expect(find.text('Расписание'), findsOneWidget);
    expect(find.text('История'), findsOneWidget);
    expect(find.text('Программа'), findsOneWidget);
  });
}
