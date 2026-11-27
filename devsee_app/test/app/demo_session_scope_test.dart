import 'package:devsee_app/app/demo_session_scope.dart';
import 'package:devsee_app/app/devsee_app.dart';
import 'package:devsee_app/app/navigation/main_shell.dart';
import 'package:devsee_app/data/local/demo_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('subscribers read the same changes from different queries', (
    tester,
  ) async {
    final repository = DemoRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      DemoSessionScope(
        repository: repository,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Builder(
                builder: (context) {
                  final session = DemoSessionScope.watch(context);
                  return Text('Feed: ${session.posts().length}');
                },
              ),
              Builder(
                builder: (context) {
                  final session = DemoSessionScope.watch(context);
                  return Text(
                    'Search: ${session.search('scope test').posts.length}',
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Feed: 12'), findsOneWidget);
    expect(find.text('Search: 0'), findsOneWidget);

    repository.publishPost(body: 'Scope test');
    await tester.pump();
    expect(find.text('Feed: 13'), findsOneWidget);
    expect(find.text('Search: 1'), findsOneWidget);
  });

  testWidgets('app owns one session across navigation and locale changes', (
    tester,
  ) async {
    final platform = tester.binding.platformDispatcher;
    platform.defaultRouteNameTestValue = '/home';
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(platform.clearDefaultRouteNameTestValue);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    DemoRepository session() =>
        DemoSessionScope.read(tester.element(find.byType(MainShell)));

    await tester.pumpWidget(const DevSeeApp());
    await tester.pumpAndSettle();
    final original = session();
    final published = original.publishPost(body: 'App session test');
    await tester.tap(find.text('Explore').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Explore').hitTestable(), findsNWidgets(2));
    expect(session(), same(original));
    await tester.pumpWidget(const DevSeeApp(locale: Locale('pt', 'BR')));
    await tester.pumpAndSettle();
    expect(session().postById(published.id), same(published));

    await tester.pumpWidget(const DevSeeApp(key: ValueKey('new-session')));
    await tester.pumpAndSettle();
    expect(session(), isNot(same(original)));
    expect(session().postById(published.id), isNull);
    expect(session().posts(), hasLength(12));
  });
}
