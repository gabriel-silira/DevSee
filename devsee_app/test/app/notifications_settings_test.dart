import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/app/navigation/side_navigation.dart';
import 'package:devsee_app/data/models/demo_preferences.dart';
import 'package:devsee_app/features/home/feed_post_details.dart';
import 'package:devsee_app/features/home/home_feed.dart';
import 'package:devsee_app/features/notifications/notifications_page.dart';
import 'package:devsee_app/features/profile/profile_editor_page.dart';
import 'package:devsee_app/features/profile/profile_page.dart';
import 'package:devsee_app/features/projects/project_details_page.dart';
import 'package:devsee_app/features/settings/settings_page.dart';
import 'package:devsee_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _open(
  WidgetTester tester,
  String path,
  Size size,
  Locale locale, {
  double scale = 1,
}) async {
  final platform = tester.binding.platformDispatcher;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  platform.defaultRouteNameTestValue = path;
  platform.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(platform.clearDefaultRouteNameTestValue);
  addTearDown(platform.clearTextScaleFactorTestValue);
  await tester.pumpWidget(DevSeeApp(locale: locale));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _choose<T>(WidgetTester tester, String label) async {
  await _tap(tester, find.byType(DropdownButtonFormField<T>));
  await _tap(tester, find.text(label).hitTestable().last);
}

Finder _notice(String id) => find.byKey(ValueKey('notice-$id'));

void main() {
  testWidgets('opens activity targets and clears the Home badge on mobile', (
    tester,
  ) async {
    await _open(
      tester,
      '/home',
      const Size(320, 568),
      const Locale('pt', 'BR'),
      scale: 2,
    );
    final home = tester.element(find.byType(HomeFeed));
    final strings = AppLocalizations.of(home);
    final repository = DemoSessionScope.read(home);
    final bell = find.byTooltip(strings.feedNotifications);
    final badge = find.descendant(of: bell, matching: find.byType(Badge));
    expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
    await _tap(tester, bell);
    final inbox = find.byType(NotificationsPage);
    expect(inbox, findsOneWidget);

    final destinations = [
      (
        'rover',
        strings.noticeProject,
        '/notifications/projects/tiny-rover',
        ProjectDetailsPage,
      ),
      (
        'follower',
        strings.noticeFollower,
        '/notifications/people/samir',
        ProfilePage,
      ),
      (
        'like',
        strings.noticeLike,
        '/notifications/posts/pump-first-run',
        FeedPostDetails,
      ),
      (
        'pump',
        strings.noticeComment,
        '/notifications/posts/pump-first-run/comments',
        FeedPostDetails,
      ),
      (
        'mention',
        strings.noticeMention,
        '/notifications/posts/bench-calibration/comments',
        FeedPostDetails,
      ),
    ];
    for (final (id, label, path, page) in destinations) {
      final scrollable = find.descendant(
        of: inbox,
        matching: find.byType(Scrollable),
      );
      tester.state<ScrollableState>(scrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(_notice(id), 180, scrollable: scrollable);
      final target = find.descendant(
        of: _notice(id),
        matching: find.text(label),
      );
      if (id == 'like') {
        await _tap(
          tester,
          find.descendant(
            of: _notice(id),
            matching: find.byTooltip(strings.noticeMarkRead),
          ),
        );
        expect(inbox, findsOneWidget);
      }
      await _tap(tester, target);
      expect(find.byType(page), findsOneWidget);
      expect(Router.of(home).routerDelegate.currentConfiguration, path);
      expect(
        repository
            .notificationsFor('lia')
            .singleWhere((item) => item.id == 'notice-$id')
            .isRead,
        isTrue,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(inbox, findsOneWidget);
    }

    final scrollable = find.descendant(
      of: inbox,
      matching: find.byType(Scrollable),
    );
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    await _tap(tester, find.text(strings.noticeMarkAll));
    expect(
      repository.notificationsFor('lia').every((item) => item.isRead),
      isTrue,
    );
    await _tap(tester, find.byType(BackButton));
    expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);

    await _tap(tester, find.widgetWithText(TextButton, strings.navProfile));
    await _tap(tester, find.byTooltip(strings.navSettings));
    expect(find.byType(SettingsPage), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(find.byType(ProfilePage).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'desktop settings retain local choices and return to their origin',
    (tester) async {
      await _open(
        tester,
        '/explore',
        const Size(1440, 900),
        const Locale('en'),
      );
      final sidebar = tester.element(find.byType(SideNavigation));
      var strings = AppLocalizations.of(sidebar);
      final repository = DemoSessionScope.read(sidebar);
      final openSettings = find.descendant(
        of: find.byType(SideNavigation),
        matching: find.byTooltip(strings.navSettings),
      );
      await _tap(tester, openSettings);
      expect(
        Router.of(sidebar).routerDelegate.currentConfiguration,
        '/explore/settings',
      );
      for (final label in [
        strings.settingsAccount,
        strings.settingsAppearance,
        strings.feedNotifications,
        strings.settingsPrivacy,
        strings.settingsLanguage,
        strings.settingsAbout,
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      await _tap(tester, find.text('Português (Brasil)'));
      expect(repository.languagePreference, DemoLanguage.portugueseBrazil);
      expect(find.text(strings.navSettings), findsNothing);
      strings = AppLocalizations.of(tester.element(find.byType(SettingsPage)));
      expect(strings.localeName, 'pt_BR');
      expect(find.text(strings.navSettings), findsOneWidget);
      await _tap(tester, find.text(strings.settingsFollowers));
      expect(repository.profileVisibility, DemoProfileVisibility.followers);
      await _tap(tester, find.text(strings.settingsBadge));
      expect(repository.showUnreadBadge, isFalse);

      await _tap(tester, find.text(strings.settingsBlock));
      await _tap(tester, find.widgetWithText(CheckboxListTile, 'Samir Haddad'));
      expect(repository.demoBlockedIds, {'samir'});
      expect(repository.isFollowing('samir'), isTrue);
      await _tap(tester, find.text(strings.settingsBlock));

      await _tap(tester, find.text(strings.settingsReport));
      await _tap(tester, find.text(strings.settingsRecordReport));
      expect(find.text(strings.manageSelectionRequired), findsNWidgets(2));
      await _tap(tester, find.text(strings.languageEnglish));
      expect(find.text(strings.manageSelectionRequired), findsNothing);
      final english = AppLocalizations.of(
        tester.element(find.byType(SettingsPage)),
      );
      expect(find.text(english.manageSelectionRequired), findsNWidgets(2));
      await _tap(tester, find.text(strings.languagePortugueseBrazil));
      expect(find.text(strings.manageSelectionRequired), findsNWidgets(2));
      await _choose<String>(tester, 'Samir Haddad');
      await _choose<DemoReportReason>(tester, strings.settingsSpam);
      await _tap(tester, find.text(strings.settingsRecordReport));
      expect(repository.demoReportCount, 1);
      expect(find.text(strings.settingsReportSaved), findsOneWidget);
      await _tap(tester, find.text(strings.settingsRecordReport));
      expect(repository.demoReportCount, 1);
      expect(find.text(strings.settingsReportExists), findsOneWidget);

      await _tap(tester, find.text(strings.profileEdit));
      expect(find.byType(ProfileEditorPage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsPage), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(
              find.widgetWithText(ChoiceChip, 'Português (Brasil)'),
            )
            .selected,
        isTrue,
      );
      await _tap(tester, find.byType(BackButton));
      expect(
        Router.of(sidebar).routerDelegate.currentConfiguration,
        '/explore',
      );
      await _tap(tester, find.widgetWithText(TextButton, strings.navHome));
      final badge = find.descendant(
        of: find.byTooltip(strings.feedNotifications),
        matching: find.byType(Badge),
      );
      expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
      expect(
        repository.notificationsFor('lia').any((item) => !item.isRead),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
