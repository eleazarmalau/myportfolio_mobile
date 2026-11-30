import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

import 'test_helpers.dart';

Finder field(String name) => find.byKey(ValueKey('education-$name'));

Future<AuthState> openForm(
  WidgetTester tester, {
  Future<http.Response> Function(http.Request)? handler,
  String? token = 'test-token',
  void Function(bool?)? onResult,
}) async {
  final client = ApiClient(
    client: MockClient(
      handler ?? (request) async => http.Response(request.body, 201),
    ),
  );
  final auth = AuthState(client, initialToken: token);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: client),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (_) => const EducationFormPage(),
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('Open education form'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open education form'));
  await tester.pumpAndSettle();
  return auth;
}

Future<void> openApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MyApp(
      apiClient: ApiClient(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/auth/token/');
          return http.Response('{"token":"test-token"}', 200);
        }),
      ),
    ),
  );
}

Future<void> completeLogin(WidgetTester tester) async {
  expect(find.byType(LoginScreen), findsOneWidget);
  expect(find.byType(EducationFormPage), findsNothing);
  await tester.enterText(find.byType(TextFormField).at(0), 'user');
  await tester.enterText(find.byType(TextFormField).at(1), 'password');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await tester.pumpAndSettle();
}

Future<void> fillValidForm(WidgetTester tester) async {
  for (final entry in {
    'title': ' Bachelor of Information Systems ',
    'institution': ' Universitas Indonesia ',
    'major': ' Information Systems ',
    'description': ' Studying application development. ',
    'thumbnail': ' https://example.com/institution.png ',
    'start-year': '2025',
    'end-year': '2029',
  }.entries) {
    await tester.enterText(field(entry.key), entry.value);
  }
}

Future<void> pressSave(WidgetTester tester, {bool settle = true}) async {
  await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Save'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
  if (settle) await tester.pumpAndSettle();
}

void usePhoneScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 640);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  testWidgets(
    'Education action card requires login and Back returns home on phone',
    (tester) async {
      usePhoneScreen(tester);
      await openApp(tester);
      await tester.ensureVisible(find.text('Add Education'));
      await tester.tap(find.text('Add Education'));
      await tester.pumpAndSettle();
      await completeLogin(tester);

      expect(find.byType(EducationFormPage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MyHomePage), findsOneWidget);
      expect(find.byType(EducationFormPage), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Drawer requires login for Education and can return Home', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Home'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Add Project'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Add Education'));
    await tester.pumpAndSettle();
    await completeLogin(tester);
    expect(find.byType(EducationFormPage), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Home'));
    await tester.pumpAndSettle();
    expect(find.byType(MyHomePage), findsOneWidget);
    expect(find.byType(EducationFormPage), findsNothing);
  });

  testWidgets('Required fields reject empty and whitespace-only input', (
    tester,
  ) async {
    await openForm(tester);
    for (final value in ['', '   ']) {
      for (final name in [
        'title',
        'institution',
        'major',
        'description',
        'start-year',
      ]) {
        await tester.enterText(field(name), value);
      }
      await pressSave(tester);
      for (final message in [
        'Enter an education title.',
        'Enter an institution.',
        'Enter a major.',
        'Enter a description.',
        'Enter a start year.',
      ]) {
        expect(find.text(message), findsOneWidget);
      }
      expect(find.byType(AlertDialog), findsNothing);
    }
  });

  testWidgets('Text and thumbnail respect model length limits', (tester) async {
    await openForm(tester);
    await fillValidForm(tester);
    for (final name in ['title', 'institution', 'major']) {
      await tester.enterText(field(name), 'a' * 256);
    }
    await tester.enterText(
      field('thumbnail'),
      'https://example.com/${'a' * 481}',
    );
    await pressSave(tester);
    expect(find.text('Use at most 255 characters.'), findsNWidgets(3));
    expect(find.text('Use at most 500 characters.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Thumbnail rejects invalid URL schemes and malformed hosts', (
    tester,
  ) async {
    await openForm(tester);
    await fillValidForm(tester);
    for (final url in [
      'not a URL',
      'ftp://example.com/image.png',
      'https://',
      'https://example..com/image.png',
      'https://-invalid.example/image.png',
    ]) {
      await tester.enterText(field('thumbnail'), url);
      await pressSave(tester);
      expect(find.text('Enter a valid HTTP or HTTPS URL.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    }
  });

  testWidgets('Years reject non-integers and values outside the model range', (
    tester,
  ) async {
    await openForm(tester);
    await fillValidForm(tester);
    for (final name in ['start-year', 'end-year']) {
      for (final value in ['abc', '2025.5', '-1', '32768']) {
        await tester.enterText(field(name), value);
        await pressSave(tester);
        expect(
          find.text('Enter a whole year from 0 to 32767.'),
          findsOneWidget,
        );
        expect(find.byType(AlertDialog), findsNothing);
      }
      await tester.enterText(
        field(name),
        name == 'start-year' ? '2025' : '2029',
      );
    }
  });

  testWidgets(
    'End year cannot precede start year and equal years are accepted',
    (tester) async {
      final requests = <http.Request>[];
      await openForm(
        tester,
        handler: (request) async {
          requests.add(request);
          return http.Response(request.body, 201);
        },
      );
      await fillValidForm(tester);
      await tester.enterText(field('end-year'), '2024');
      await pressSave(tester);
      expect(
        find.text('End year must not be before start year.'),
        findsOneWidget,
      );
      expect(find.byType(AlertDialog), findsNothing);
      expect(requests, isEmpty);

      await tester.enterText(field('end-year'), '2025');
      await pressSave(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(jsonDecode(requests.single.body)['end_year'], 2025);
    },
  );

  testWidgets('201 sends normalized fields and token then returns true on OK', (
    tester,
  ) async {
    final requests = <http.Request>[];
    bool? result;
    await openForm(
      tester,
      handler: (request) async {
        requests.add(request);
        return http.Response(request.body, 201);
      },
      onResult: (value) => result = value,
    );
    await fillValidForm(tester);
    await pressSave(tester);
    final request = requests.single;
    expect(request.method, 'POST');
    expect(request.url.path, '/api/v1/education/');
    expect(request.headers['Authorization'], 'Token test-token');
    expect(jsonDecode(request.body), {
      'title': 'Bachelor of Information Systems',
      'institution': 'Universitas Indonesia',
      'major': 'Information Systems',
      'description': 'Studying application development.',
      'thumbnail': 'https://example.com/institution.png',
      'start_year': 2025,
      'end_year': 2029,
    });
    expect(find.text('Education saved!'), findsOneWidget);
    expect(
      find.text(
        'Bachelor of Information Systems at Universitas Indonesia '
        'has been saved.',
      ),
      findsOneWidget,
    );
    expect(result, isNull);
    await tester.tap(find.widgetWithText(TextButton, 'OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(EducationFormPage), findsNothing);
    expect(find.text('Open education form'), findsOneWidget);
    expect(result, isTrue);
  });

  testWidgets(
    'Optional values may be blank and model boundary values are valid',
    (tester) async {
      final requests = <http.Request>[];
      await openForm(
        tester,
        handler: (request) async {
          requests.add(request);
          return http.Response(request.body, 201);
        },
      );
      await fillValidForm(tester);
      await tester.enterText(field('thumbnail'), '   ');
      await tester.enterText(field('end-year'), '   ');
      await tester.enterText(field('start-year'), '0');
      for (final name in ['title', 'institution', 'major']) {
        await tester.enterText(field(name), 'a' * 255);
      }
      await pressSave(tester);
      final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(body['thumbnail'], '');
      expect(body['end_year'], isNull);
      expect(body['start_year'], 0);
      for (final name in ['title', 'institution', 'major']) {
        expect(body[name], 'a' * 255);
      }
      expect(find.text('Education saved!'), findsOneWidget);
    },
  );

  testWidgets('Save remains reachable on phone with the keyboard open', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await openForm(tester);
    await fillValidForm(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.resetViewInsets);
    await tester.showKeyboard(field('end-year'));
    await tester.pumpAndSettle();
    await pressSave(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Guest finishes login before sending education with the new token',
    (tester) async {
      final paths = <String>[];
      final auth = await openForm(
        tester,
        token: null,
        handler: (request) async {
          paths.add(request.url.path);
          if (request.url.path == '/api/v1/auth/token/') {
            return http.Response('{"token":"new-token"}', 200);
          }
          expect(request.headers['Authorization'], 'Token new-token');
          return http.Response(request.body, 201);
        },
      );
      await fillValidForm(tester);
      await pressSave(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(paths, isEmpty);
      await completeLogin(tester);
      expect(auth.token, 'new-token');
      expect(paths, ['/api/v1/auth/token/', '/api/v1/education/']);
      expect(find.text('Education saved!'), findsOneWidget);
    },
  );

  testWidgets('Cancelling login preserves education without sending a POST', (
    tester,
  ) async {
    var calls = 0;
    await openForm(
      tester,
      token: null,
      handler: (_) async {
        calls++;
        return http.Response('{}', 500);
      },
    );
    await fillValidForm(tester);
    await pressSave(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(find.text(' Bachelor of Information Systems '), findsOneWidget);
    expect(tester.widget<TextFormField>(field('title')).enabled, isTrue);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets(
    '401 clears the local token and opens login without retrying POST',
    (tester) async {
      final paths = <String>[];
      final auth = await openForm(
        tester,
        handler: (request) async {
          paths.add(request.url.path);
          return http.Response('{"detail":"Invalid token"}', 401);
        },
      );
      await fillValidForm(tester);
      await pressSave(tester);
      expect(auth.isLoggedIn, isFalse);
      expect(paths, ['/api/v1/education/']);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(' Bachelor of Information Systems '), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final status in [400, 403, 500, 200]) {
    testWidgets(
      '$status preserves education and shows an error without success',
      (tester) async {
        final auth = await openForm(
          tester,
          handler: (_) async => http.Response('{"detail":"Rejected"}', status),
        );
        await fillValidForm(tester);
        await pressSave(tester);
        final message = switch (status) {
          400 => 'Invalid input:',
          403 => 'This account does not have permission to add education.',
          _ => 'Failed to save education ($status)',
        };
        expect(find.textContaining(message), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(' Bachelor of Information Systems '), findsOneWidget);
        expect(auth.isLoggedIn, isTrue);
        expect(tester.widget<TextFormField>(field('title')).enabled, isTrue);
      },
    );
  }

  testWidgets('Network failure preserves education and enables Save again', (
    tester,
  ) async {
    await openForm(
      tester,
      handler: (_) async => throw http.ClientException('Network unavailable'),
    );
    await fillValidForm(tester);
    await pressSave(tester);
    expect(find.textContaining('Check your connection'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(' Bachelor of Information Systems '), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('Pending Save disables inputs and prevents duplicate POSTs', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    var calls = 0;
    await openForm(
      tester,
      handler: (_) async {
        calls++;
        return response.future;
      },
    );
    await fillValidForm(tester);
    await pressSave(tester, settle: false);
    await tester.pump();
    expect(calls, 1);
    expect(find.text('Saving...'), findsOneWidget);
    expect(tester.widget<TextFormField>(field('title')).enabled, isFalse);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    expect(calls, 1);
    response.complete(http.Response('{"detail":"Unavailable"}', 500));
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);
    expect(tester.widget<TextFormField>(field('title')).enabled, isTrue);
  });
}
