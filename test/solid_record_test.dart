import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solid_record/main.dart';

void main() {
  setUp(
    () =>
        SharedPreferences.setMockInitialValues({'solidrecord.notes.v1': '[]'}),
  );

  testWidgets('create, reload, search, edit and delete a persisted note', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SolidRecordApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Field notes');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Remember the green notebook',
    );
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();
    expect(find.text('Field notes'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(
      (jsonDecode(prefs.getString('solidrecord.notes.v1')!) as List).length,
      1,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const SolidRecordApp());
    await tester.pumpAndSettle();
    expect(find.text('Field notes'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'GREEN');
    await tester.pumpAndSettle();
    expect(find.text('Field notes'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no match');
    await tester.pumpAndSettle();
    expect(find.text('No matching thoughts yet.'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Field notes'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Updated field notes');
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();
    expect(find.text('Updated field notes'), findsOneWidget);
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Updated field notes'), findsNothing);
    expect(jsonDecode(prefs.getString('solidrecord.notes.v1')!), isEmpty);
  });

  testWidgets('pin, archive and restore keep the note in the correct library', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'solidrecord.notes.v1': jsonEncode([
        Note(
          id: 'one',
          title: 'Keep this',
          body: 'A thought',
          updated: DateTime.now(),
        ).toJson(),
      ]),
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 1000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SolidRecordApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pin note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pinned notes'));
    await tester.pumpAndSettle();
    expect(find.text('Keep this'), findsOneWidget);
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive note'));
    await tester.pumpAndSettle();
    expect(find.text('Keep this'), findsNothing);
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(find.text('Keep this'), findsOneWidget);
    await tester.tap(find.byTooltip('Note options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pinned notes'));
    await tester.pumpAndSettle();
    expect(find.text('Keep this'), findsOneWidget);
  });

  testWidgets(
    'mobile editor guards unsaved changes and supports keyboard space',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SolidRecordApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create a note'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(1), 'Unsaved thought');
      await tester.tap(find.byTooltip('Back to notes'));
      await tester.pumpAndSettle();
      expect(find.text('Your changes haven’t been saved yet.'), findsOneWidget);
      await tester.tap(find.text('Keep writing'));
      await tester.pumpAndSettle();
      expect(find.text('Unsaved thought'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.tap(find.text('Save note'));
      await tester.pumpAndSettle();
      expect(find.text('Untitled note'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
