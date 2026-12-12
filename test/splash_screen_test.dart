import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solid_record/branding.dart';
import 'package:solid_record/splash_screen.dart';

void main() {
  testWidgets('splash animates once then reveals the already mounted library', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(child: Scaffold(body: Text('Library ready'))),
      ),
    );
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('SolidRecord'), findsOneWidget);
    expect(find.text('Library ready'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    final progress = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(progress.value, greaterThan(0));
    expect(progress.value, lessThan(1));
    await tester.pumpAndSettle();
    expect(find.byType(AppLogo), findsNothing);
    expect(find.text('Library ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion opens the library immediately', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SplashScreen(child: Scaffold(body: Text('Library ready'))),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(AppLogo), findsNothing);
    expect(find.text('Library ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
