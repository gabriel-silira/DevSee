import 'package:flutter/widgets.dart';

import '../data/local/demo_repository.dart';

class DemoSessionScope extends InheritedNotifier<DemoRepository> {
  const DemoSessionScope({
    super.key,
    required DemoRepository repository,
    required super.child,
  }) : super(notifier: repository);

  /// Subscribes a widget to changes in the shared demo repository.
  static DemoRepository watch(BuildContext context) =>
      _require(context.dependOnInheritedWidgetOfExactType<DemoSessionScope>());

  /// Retrieves the shared repository without subscribing to changes.
  static DemoRepository read(BuildContext context) =>
      _require(context.getInheritedWidgetOfExactType<DemoSessionScope>());

  static DemoRepository _require(DemoSessionScope? scope) {
    if (scope == null) throw StateError('Missing DemoSessionScope');
    return scope.notifier!;
  }
}
