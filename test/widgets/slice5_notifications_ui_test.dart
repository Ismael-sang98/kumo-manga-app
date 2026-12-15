import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/providers/settings_provider.dart';
import 'package:manga_app/widgets/profile/notifications_settings_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fixtures/fake_adapters.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('Slice 5 — NotificationsSettingsCard', () {
    testWidgets(
      'demande POST_NOTIFICATIONS uniquement sur toggle ON et planifie la fréquence',
      (tester) async {
        final settings = SettingsProvider();
        await settings.initialized;
        final notifications = FakeLocalNotificationAdapter(
          grantPermission: true,
        );
        final scheduler = FakeBackgroundSchedulerAdapter();
        var manualChecks = 0;

        await tester.pumpWidget(
          ChangeNotifierProvider.value(
            value: settings,
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: NotificationsSettingsCard(
                    notificationAdapter: notifications,
                    schedulerAdapter: scheduler,
                    onCheckNow: () async {
                      manualChecks++;
                      return 2;
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        // On mount, zero permission requests!
        expect(notifications.permissionRequestCount, 0);
        expect(settings.chapterNotificationsEnabled, isFalse);

        // Toggle ON -> requests permission once & schedules 12h periodic check.
        await tester.tap(
          find.byKey(const ValueKey('chapter-notifications-switch')),
        );
        await tester.pumpAndSettle();

        expect(notifications.permissionRequestCount, 1);
        expect(settings.chapterNotificationsEnabled, isTrue);
        expect(scheduler.scheduledFrequency, const Duration(hours: 12));

        // Change interval to 6h.
        await tester.tap(find.byKey(const ValueKey('check-interval-6')));
        await tester.pumpAndSettle();
        expect(settings.chapterCheckIntervalHours, 6);
        expect(scheduler.scheduledFrequency, const Duration(hours: 6));

        // Tap "Vérifier maintenant".
        await tester.tap(
          find.byKey(const ValueKey('check-chapters-now-button')),
        );
        await tester.pumpAndSettle();
        expect(manualChecks, 1);
        expect(
          find.text('2 manga(s) avec de nouveaux chapitres.'),
          findsOneWidget,
        );
      },
    );
  });
}
