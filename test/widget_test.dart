import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/achievement_form.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Finder input(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> fill(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(input(label));
  await tester.enterText(input(label), value);
  await tester.pump();
}

Future<void> save(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Simpan'));
  await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan'));
  await tester.pumpAndSettle();
}

Future<void> date(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
  final field = find.descendant(
    of: find.byType(DatePickerDialog),
    matching: find.byType(TextField),
  );
  await tester.enterText(field, value);
  await tester.tap(find.widgetWithText(TextButton, 'OK'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Guest can retry the public list and open experience details', (
    tester,
  ) async {
    var attempts = 0;
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/experiences/');
        expect(request.headers.containsKey('authorization'), isFalse);
        attempts++;
        if (attempts <= 2) return http.Response('Unavailable', 503);
        return http.Response(
          jsonEncode([
            {
              'id': 'experience-id',
              'title': 'Teaching Assistant',
              'organization': 'Universitas Indonesia',
              'description': 'Laboratorium',
              'started_at': '2026-01-02',
              'is_ongoing': true,
            },
          ]),
          200,
        );
      }),
    );
    await tester.pumpWidget(MyApp(apiClient: api));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Experiences'));
    await tester.pumpAndSettle();
    for (var retry = 0; retry < 2; retry++) {
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Teaching Assistant'));
    await tester.pumpAndSettle();
    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(find.text('Masih berlangsung'), findsOneWidget);
    expect(attempts, 3);
  });

  testWidgets('Add Experience opens login before opening the form', (
    tester,
  ) async {
    final apiClient = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/auth/token/');
        return http.Response('{"token":"test-token"}', 200);
      }),
    );
    await tester.pumpWidget(MyApp(apiClient: apiClient));

    await tester.tap(find.text('Tambah Pengalaman'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ExperienceForm), findsNothing);

    await fill(tester, 'Username', 'portfolio-owner');
    await fill(tester, 'Password', 'test-password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.byType(ExperienceForm), findsOneWidget);
  });

  testWidgets(
    'Achievement form opens and keeps rank separate from organization',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AchievementForm()));
      expect(tester.takeException(), isNull);

      await fill(tester, 'Nama Achievement', 'Programming Contest');
      await fill(tester, 'Tahun', '2026');
      await fill(tester, 'Organisasi/Institusi Pengalaman', 'Ristek');
      await fill(tester, 'Deskripsi', 'Team competition');
      final rank = find.byType(DropdownButton<String>);
      await tester.ensureVisible(rank);
      await tester.tap(rank);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gold').last);
      await tester.pumpAndSettle();

      await save(tester);
      expect(find.text('Organisasi: Ristek'), findsOneWidget);
      expect(find.text('Rank: Gold'), findsOneWidget);
    },
  );

  testWidgets('Experience rejects whitespace, long names and malformed logos', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExperienceForm()));
    await fill(tester, 'Nama Pengalaman', '   ');
    await fill(tester, 'Organisasi/Institusi Pengalaman', '   ');
    await fill(tester, 'Deskripsi', '   ');
    await fill(tester, 'Tautan gambar', 'not a URL');
    await save(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Nama pengalaman tidak boleh kosong!'), findsOneWidget);
    expect(
      find.text('Organisasi pengalaman tidak boleh kosong!'),
      findsOneWidget,
    );
    expect(find.text('Deskripsi wajib diisi!'), findsOneWidget);
    expect(find.text('Tanggal mulai wajib diisi!'), findsOneWidget);
    expect(
      find.text('Masukkan URL logo HTTP/HTTPS yang valid!'),
      findsOneWidget,
    );
    await fill(tester, 'Nama Pengalaman', 'a' * 256);
    await save(tester);
    expect(find.text('Nama pengalaman maksimal 255 karakter!'), findsOneWidget);
  });

  testWidgets(
    'Experience preserves every input, checks dates and resets all state',
    (tester) async {
      final savedExperiences = <Map<String, dynamic>>[];
      final apiClient = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            return http.Response(jsonEncode(savedExperiences), 200);
          }
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/experiences/');
          expect(request.headers['authorization'], 'Token test-token');
          final payload = jsonDecode(request.body) as Map<String, dynamic>;
          expect(payload.containsKey('id'), isFalse);
          final saved = {...payload, 'id': 'saved-id'};
          savedExperiences.add(saved);
          return http.Response(jsonEncode(saved), 201);
        }),
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ApiClient>.value(value: apiClient),
            ChangeNotifierProvider(
              create: (_) => AuthState(apiClient, initialToken: 'test-token'),
            ),
          ],
          child: const MaterialApp(home: ExperienceForm()),
        ),
      );
      await fill(tester, 'Nama Pengalaman', 'Teaching Assistant');
      await fill(
        tester,
        'Organisasi/Institusi Pengalaman',
        'Universitas Indonesia',
      );
      await fill(tester, 'Tautan gambar', 'https://example.com/logo.png');
      await fill(tester, 'Lokasi', 'Depok');
      await fill(tester, 'Deskripsi', 'Membantu praktikum');
      await fill(tester, 'Skills (opsional)', 'Django, Leadership');
      await date(tester, 'Pilih tanggal mulai', '01/02/2026');
      await date(tester, 'Pilih tanggal selesai (opsional)', '01/01/2026');
      await save(tester);
      expect(
        find.text('Tanggal selesai tidak boleh sebelum tanggal mulai!'),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);
      await date(tester, 'Selesai: 1/1/2026', '01/03/2026');
      await save(tester);
      expect(find.text('Ringkasan Pengalaman'), findsOneWidget);
      for (final line in [
        'Nama Pengalaman: Teaching Assistant',
        'Organisasi: Universitas Indonesia',
        'Organization logo: https://example.com/logo.png',
        'Lokasi: Depok',
        'Deskripsi: Membantu praktikum',
        'Skills: Django, Leadership',
        'Tanggal Mulai: 2/1/2026',
        'Tanggal Selesai: 3/1/2026',
      ]) {
        expect(find.text(line), findsOneWidget);
      }
      await tester.tap(find.widgetWithText(TextButton, 'OK'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih tanggal mulai'), findsOneWidget);
      expect(find.text('Pilih tanggal selesai (opsional)'), findsOneWidget);
      for (final editable in tester.widgetList<EditableText>(
        find.byType(EditableText),
      )) {
        expect(editable.controller.text, isEmpty);
      }
      await fill(tester, 'Nama Pengalaman', 'Pengalaman kedua');
      await fill(tester, 'Organisasi/Institusi Pengalaman', 'Organisasi kedua');
      await fill(tester, 'Lokasi', 'Jakarta');
      await fill(tester, 'Deskripsi', 'Deskripsi kedua');
      await date(tester, 'Pilih tanggal mulai', '02/01/2026');
      await save(tester);
      expect(find.text('Organization logo: '), findsOneWidget);
      expect(find.text('Skills: '), findsOneWidget);
      expect(find.text('Tanggal Selesai: Masih berlangsung'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Lihat daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Pengalaman kedua'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
