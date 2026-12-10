import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chillhub/ui/personal_screens.dart';

void main() {
  testWidgets(
    'playlist name form rejects blanks and stays usable at 360px/130%',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: const Scaffold(body: PlaylistNameDialog()),
        ),
      );
      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.tap(find.text('Lưu'));
      await tester.pump();
      expect(find.text('Tên cần từ 1–50 ký tự.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
