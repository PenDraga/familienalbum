import 'package:familienalbum/features/media/expandable_caption.dart';
import 'package:familienalbum/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(String text) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('de', 'CH'),
  home: Scaffold(backgroundColor: Colors.black, body: SizedBox(width: 360, child: ExpandableCaption(text: text))),
);

void main() {
  testWidgets('Vier Zeilen mit Zeilenumbrüchen: «Mehr» erscheint, Tipp zeigt alles, «Weniger» klappt zu', (tester) async {
    const text = '6 Mönet Kontrolle bim Kinderarzt 👨‍⚕️ ❤️\n⚖️ 8.1 Kg\n📏 68.3cm\n👶 46.8 cm';
    await tester.pumpWidget(app(text));
    expect(find.text('Mehr'), findsOneWidget);
    // zugeklappt: höchstens drei Zeilen
    final collapsed = tester.widget<Text>(find.text(text));
    expect(collapsed.maxLines, 3);

    await tester.tap(find.text('Mehr'));
    await tester.pump();
    expect(find.text('Weniger'), findsOneWidget);
    expect(tester.widget<Text>(find.text(text)).maxLines, isNull);

    await tester.tap(find.text('Weniger'));
    await tester.pump();
    expect(find.text('Mehr'), findsOneWidget);
  });

  testWidgets('Kurze Beschreibung: kein «Mehr»', (tester) async {
    await tester.pumpWidget(app('Erster Schneetag'));
    expect(find.text('Mehr'), findsNothing);
    expect(find.text('Erster Schneetag'), findsOneWidget);
  });
}
