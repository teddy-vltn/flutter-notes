import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/delegates/NoteSearchDelegate.dart';
import 'package:blog/models/Note.model.dart';
import 'package:blog/ui/list/NoteListView.dart';
import 'package:blog/utils/quill_text_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Issue #2 — Quill Delta Duz Metin Ayristirmasi, Arama ve Onizleme', () {
    const String formattedQuillJson =
        '[{"insert":"Yazilim Muhendisligi","attributes":{"bold":true}},'
        '{"insert":" dersi final hazirlik\\n"}]';

    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
      'T1 [Regresyon / AK1]: Kalin bicimli notta insert, bold veya attributes arandiginda yanlis eslesme donmez',
      (WidgetTester tester) async {
        final noteCubit = NoteCubit();
        await tester.pump();
        noteCubit.add(
          Note(
            title: 'Ders Notu',
            description: 'Hafta 2',
            content: formattedQuillJson,
          ),
        );

        for (final jsonKeyword in ['insert', 'bold', 'attributes']) {
          await tester.pumpWidget(
            BlocProvider<NoteCubit>.value(
              value: noteCubit,
              child: MaterialApp(
                home: Scaffold(
                  body: NoteListView(query: jsonKeyword),
                ),
              ),
            ),
          );
          await tester.pump();

          expect(find.text('Ders Notu'), findsNothing);
          expect(find.text('No notes available'), findsOneWidget);
        }

        await noteCubit.close();
      },
    );

    testWidgets(
      'T2 [Normal / AK2]: Gercek duz metin, baslik ve aciklama aramalarinda ilgili not listelenir',
      (WidgetTester tester) async {
        final noteCubit = NoteCubit();
        await tester.pump();
        noteCubit.add(
          Note(
            title: 'Ders Notu',
            description: 'Sprint Ozeti',
            content: formattedQuillJson,
          ),
        );

        await tester.pumpWidget(
          BlocProvider<NoteCubit>.value(
            value: noteCubit,
            child: MaterialApp(
              home: Scaffold(
                body: NoteListView(query: 'Muhendisligi'),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Ders Notu'), findsOneWidget);
        await noteCubit.close();
      },
    );

    test(
      'T3 [Normal & Sinir / AK1]: Note.preview JSON anahtarlari olmadan duz metin uretir ve 250 karakterde kirpar',
      () {
        final shortNote = Note(title: 'Kisa', content: formattedQuillJson);
        expect(shortNote.preview.contains('insert'), isFalse);
        expect(shortNote.preview.contains('bold'), isFalse);
        expect(shortNote.preview, contains('Yazilim Muhendisligi dersi'));

        final String longText = 'A' * 265;
        final longNote = Note(
          title: 'Uzun',
          content: '[{"insert":"$longText\\n"}]',
        );
        expect(longNote.preview.length, equals(MAX_PREVIEW_LENGTH + 3));
        expect(longNote.preview.endsWith('...'), isTrue);
      },
    );

    test(
      'T4 [Olumsuz-Hata & Sinir]: Bos veya bozuk JSON metinde QuillTextHelper cokmeden geri donus yapar',
      () {
        expect(QuillTextHelper.extractPlainText(''), equals(''));
        expect(QuillTextHelper.extractPlainText('   '), equals(''));
        expect(
          QuillTextHelper.extractPlainText('Eski bozuk kayit {json degil'),
          equals('Eski bozuk kayit {json degil'),
        );
      },
    );

    testWidgets(
      'T5 [Normal / AK2]: NoteSearchDelegate.buildSuggestions eslesen basliklari onerir, JSON anahtarlarini eler',
      (WidgetTester tester) async {
        final noteCubit = NoteCubit();
        await tester.pump();
        noteCubit.add(
          Note(
            title: 'Mimari Analiz',
            description: 'Quill testi',
            content: formattedQuillJson,
          ),
        );

        await tester.pumpWidget(
          BlocProvider<NoteCubit>.value(
            value: noteCubit,
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () {
                      showSearch(
                        context: context,
                        delegate: NoteSearchDelegate(),
                      );
                    },
                    child: const Text('Aramayi Ac'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Aramayi Ac'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'Mimari');
        await tester.pump();
        expect(find.widgetWithText(ListTile, 'Mimari Analiz'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'insert');
        await tester.pump();
        expect(find.text('No matching note suggestions'), findsOneWidget);

        await noteCubit.close();
      },
    );
  });
}
