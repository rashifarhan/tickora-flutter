import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tickora/app/di/injection.dart';
import 'package:tickora/core/database/app_database.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/test_database.dart';

void main() {
  test(
    'disposing dependencies disposes the router and closes the database',
    () async {
      final database = await openTestDatabase();
      await configureDependencies(database: database, clock: FakeClock());
      final router = resolve<GoRouter>();

      await disposeDependencies();

      expect(database.db.isOpen, isFalse);
      // A disposed ChangeNotifier rejects new listeners (debug assertion).
      expect(
        () => router.routerDelegate.addListener(() {}),
        throwsFlutterError,
      );
    },
  );

  test(
    'discarding dependencies leaves the database open for its owner',
    () async {
      final database = await openTestDatabase();
      addTearDown(database.close);
      await configureDependencies(database: database, clock: FakeClock());

      await discardDependencies();

      expect(database.db.isOpen, isTrue);
      expect(() => resolve<AppDatabase>(), throwsA(anything));
    },
  );
}
