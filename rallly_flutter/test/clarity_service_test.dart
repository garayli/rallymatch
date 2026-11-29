import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rallly/l10n/app_localizations.dart';
import 'package:rallly/services/clarity_service.dart';
import 'package:rallly/widgets/clarity_consent_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, AuthState, Session, User;

void main() {
  // What the fake SDK was asked to do, in order.
  late List<String> sdkCalls;

  setUp(() {
    clarityService.consent.value = null;
    sdkCalls = [];
    clarityService
      ..sdkInitialize = ((_, __) {
        sdkCalls.add('initialize');
        return true;
      })
      ..sdkResume = (() {
        sdkCalls.add('resume');
        return true;
      })
      ..sdkConsent = ((allowed) {
        sdkCalls.add('consent:$allowed');
        return true;
      })
      ..sdkPause = (() {
        sdkCalls.add('pause');
        return true;
      });
  });

  /// Puts the service in the recording state, using a throwaway widget.
  Future<void> startRecording(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }));
    await clarityService.setConsent(true, ctx);
    expect(sdkCalls.last, 'consent:true');
    sdkCalls.clear();
  }

  test('is on for Android and iOS, off elsewhere', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(clarityService.available, isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(clarityService.available, isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(clarityService.available, isFalse);
  });

  test('load restores the saved answer, and null when never asked', () async {
    SharedPreferences.setMockInitialValues({});
    await clarityService.load();
    expect(clarityService.consent.value, isNull);

    SharedPreferences.setMockInitialValues({'clarity_consent': true});
    await clarityService.load();
    expect(clarityService.consent.value, isTrue);
  });

  testWidgets('setConsent saves the answer, both ways', (tester) async {
    SharedPreferences.setMockInitialValues({});
    late BuildContext ctx;
    await tester.pumpWidget(Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }));

    await clarityService.setConsent(true, ctx);
    expect(clarityService.consent.value, isTrue);
    expect((await SharedPreferences.getInstance()).getBool('clarity_consent'),
        isTrue);

    await clarityService.setConsent(false, ctx);
    expect(clarityService.consent.value, isFalse);
    expect((await SharedPreferences.getInstance()).getBool('clarity_consent'),
        isFalse);
  });

  testWidgets('the prompt appears once on mobile and saves a "no"',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }),
    ));

    final asked = askClarityConsentIfNeeded(ctx);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    await asked;
    expect(clarityService.consent.value, isFalse);

    // Answered: never asked again.
    await askClarityConsentIfNeeded(ctx);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the prompt never appears off mobile', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }),
    ));

    await askClarityConsentIfNeeded(ctx);
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    expect(clarityService.consent.value, isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('withdrawing stops recording even after the screen has gone',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await startRecording(tester);
    late BuildContext ctx;
    await tester.pumpWidget(Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    }));
    await tester.pumpWidget(const SizedBox()); // unmounts ctx
    expect(ctx.mounted, isFalse);

    await clarityService.setConsent(false, ctx);
    expect(sdkCalls, ['consent:false', 'pause']);
    expect(clarityService.consent.value, isFalse);
    expect((await SharedPreferences.getInstance()).getBool('clarity_consent'),
        isFalse);
  });

  testWidgets('reset pauses recording and forgets the answer', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await startRecording(tester);

    final done = clarityService.reset();
    // Stopped before reset's first await.
    expect(sdkCalls, ['consent:false', 'pause']);
    expect(clarityService.consent.value, isNull);
    await done;
    expect((await SharedPreferences.getInstance()).containsKey('clarity_consent'),
        isFalse);
  });

  group('auth events', () {
    final session = Session(
      accessToken: 'token',
      tokenType: 'bearer',
      user: const User(
        id: 'u1',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-01-01T00:00:00Z',
      ),
    );

    Future<void> send(AuthChangeEvent event, Session? s) async {
      clarityService.onAuthStateChange(AuthState(event, s));
      await Future<void>.delayed(Duration.zero); // let reset() finish
    }

    testWidgets('signedOut resets consent and stops recording',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await startRecording(tester);

      clarityService.onAuthStateChange(
          const AuthState(AuthChangeEvent.signedOut, null));
      expect(sdkCalls, ['consent:false', 'pause']);
      expect(clarityService.consent.value, isNull);
      await tester.pump();
      expect(
          (await SharedPreferences.getInstance())
              .containsKey('clarity_consent'),
          isFalse);
    });

    test('a cold start with no saved session resets too', () async {
      SharedPreferences.setMockInitialValues({'clarity_consent': true});
      await clarityService.load();
      await send(AuthChangeEvent.initialSession, null);
      expect(clarityService.consent.value, isNull);
      expect(
          (await SharedPreferences.getInstance())
              .containsKey('clarity_consent'),
          isFalse);
    });

    test('a signed-in cold start, sign-in or token refresh keeps the answer',
        () async {
      SharedPreferences.setMockInitialValues({'clarity_consent': true});
      await clarityService.load();
      await send(AuthChangeEvent.initialSession, session);
      await send(AuthChangeEvent.signedIn, session);
      await send(AuthChangeEvent.tokenRefreshed, session);
      expect(sdkCalls, isEmpty);
      expect(clarityService.consent.value, isTrue);
      expect((await SharedPreferences.getInstance()).getBool('clarity_consent'),
          isTrue);
    });
  });

  testWidgets('after reset the prompt appears again', (tester) async {
    SharedPreferences.setMockInitialValues({'clarity_consent': false});
    await clarityService.load();
    await clarityService.reset();
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }),
    ));

    final asked = askClarityConsentIfNeeded(ctx);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    await tester.pumpAndSettle();
    await asked;
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
