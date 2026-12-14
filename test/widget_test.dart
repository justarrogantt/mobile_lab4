import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4/main.dart';

void main() {
  testWidgets('Calendar and form fit a narrow screen with keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(const MyApp());
    expect(find.byTooltip('Следующий месяц'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Событие'));
    await tester.pumpAndSettle();
    expect(find.text('Новое событие'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Встреча');
    tester.view.viewInsets = FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Закрыть'));
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();
    expect(find.text('Новое событие'), findsNothing);
  });
}
