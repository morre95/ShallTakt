import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shelltakt/app/shelltakt_app.dart';
import 'package:shelltakt/core/platform/authenticator.dart';
import 'package:shelltakt/core/platform/device_service.dart';
import 'package:shelltakt/core/platform/document_access.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/preferences.dart';
import 'package:shelltakt/core/storage/secure_store.dart';
import 'package:shelltakt/features/connections/data/connection_repository.dart';
import 'package:shelltakt/features/demo/demo_connector.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';
import 'package:shelltakt/features/sessions/application/terminal_session.dart';
import 'package:shelltakt/features/settings/application/settings_controller.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';
import 'package:shelltakt/l10n/generated/app_localizations.dart';
import 'package:shelltakt/l10n/generated/app_localizations_sv.dart';

import 'builders.dart';
import 'fakes.dart';

/// Phone sizes from the design, in logical pixels.
const smallPhone = Size(360, 800);
const mediumPhone = Size(390, 844);
const largePhone = Size(412, 915);
const landscapePhone = Size(844, 390);

/// The whole app with everything outside it replaced by fakes.
class TestApp {
  TestApp._(this.tester, this.container, this.database);

  final WidgetTester tester;
  final ProviderContainer container;
  final AppDatabase database;

  final AppLocalizations l10n = AppLocalizationsSv();

  static Future<TestApp> start(
    WidgetTester tester, {
    Size size = mediumPhone,
    double textScale = 1,
    AppSettings settings = const AppSettings(),
    List<ConnectionProfile> connections = const [],
    FakeConnector? connector,
    FakeAuthenticator? authenticator,
    FakeDeviceService? device,
    FakeDocumentAccess? documents,
    MemorySecureStore? secureStore,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await preferences.setString(
      SettingsController.storageKey,
      jsonEncode(settings.withLanguage('sv').toJson()),
    );

    final database = memoryDatabase();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        preferencesProvider.overrideWithValue(preferences),
        databaseProvider.overrideWithValue(database),
        secureStoreProvider.overrideWithValue(
          secureStore ?? MemorySecureStore(),
        ),
        authenticatorProvider.overrideWithValue(
          authenticator ?? FakeAuthenticator(),
        ),
        deviceServiceProvider.overrideWithValue(device ?? FakeDeviceService()),
        documentAccessProvider.overrideWithValue(
          documents ?? FakeDocumentAccess(),
        ),
        shellConnectorProvider(
          false,
        ).overrideWithValue(connector ?? FakeConnector()),
        shellConnectorProvider(
          true,
        ).overrideWithValue(const DemoConnector(stepDelay: Duration.zero)),
      ],
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await database.close();
    });
    for (final connection in connections) {
      await container.read(connectionRepositoryProvider).save(connection);
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ShellTaktApp(),
      ),
    );
    final app = TestApp._(tester, container, database);
    await app.settle();
    return app;
  }

  TerminalSession get session => container.read(sessionManagerProvider).active!;

  AppSettings get settings => container.read(settingsProvider);

  /// What is on disk. Read directly, because a stream would wait for a timer
  /// that only runs when the test pumps.
  Future<List<ConnectionProfile>> savedConnections() =>
      database.select(database.connections).get();

  Future<List<HistoryRow>> savedHistory() =>
      database.select(database.historyEntries).get();

  /// Lets animations and streams finish. Not `pumpAndSettle`, because the
  /// cursor blinks for ever.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Like [settle], for what reads a stream only once. That ends on the real
  /// event loop, which stands still in a test.
  Future<void> settleReads() async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settle();
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await settle();
  }

  Future<void> tapText(String text) => tap(find.text(text).last);

  Future<void> tapTooltip(String label) => tap(find.byTooltip(label).last);

  Future<void> scrollTo(Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await settle();
  }

  /// Makes everything that uses the database wait until the returned function
  /// is called.
  Future<void> Function() holdDatabase() {
    final release = Completer<void>();
    final hold = database.transaction(() => release.future);
    return () async {
      release.complete();
      await hold;
      await settle();
    };
  }

  /// Opens the demo from the first screen.
  Future<void> openDemo() async {
    await tapText(l10n.connectionsDemo);
    await settle();
  }

  /// Shows a system keyboard of a realistic height.
  Future<void> showKeyboard({double height = 300}) async {
    tester.view.viewInsets = FakeViewPadding(bottom: height);
    await settle();
  }

  void sendBack() => tester.binding.handlePopRoute();
}

/// The contents of the fake system clipboard.
class FakeClipboard {
  FakeClipboard(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => switch (call.method) {
        'Clipboard.setData' =>
          text = (call.arguments as Map)['text'] as String?,
        'Clipboard.getData' => {'text': text},
        'Clipboard.hasStrings' => {'value': text != null},
        _ => null,
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  String? text;
}
