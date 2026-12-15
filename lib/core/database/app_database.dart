import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:travelsplit/core/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Trips,
    Participants,
    ExpenseCategories,
    Expenses,
    ExpenseAllocations,
    Settlements,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'travelsplit'));

  /// Custom executor for tests (memory or temp file).
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedDefaultCategories();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Schema v1 is the initial release. Future migrations go here.
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _seedDefaultCategories() async {
    const defaults = <ExpenseCategoriesCompanion>[
      ExpenseCategoriesCompanion(
        id: Value('accommodation'),
        nameKey: Value('category_accommodation'),
        iconKey: Value('hotel'),
        isDefault: Value(true),
        sortOrder: Value(10),
      ),
      ExpenseCategoriesCompanion(
        id: Value('food_drinks'),
        nameKey: Value('category_food_drinks'),
        iconKey: Value('restaurant'),
        isDefault: Value(true),
        sortOrder: Value(20),
      ),
      ExpenseCategoriesCompanion(
        id: Value('transport'),
        nameKey: Value('category_transport'),
        iconKey: Value('directions_bus'),
        isDefault: Value(true),
        sortOrder: Value(30),
      ),
      ExpenseCategoriesCompanion(
        id: Value('fuel'),
        nameKey: Value('category_fuel'),
        iconKey: Value('local_gas_station'),
        isDefault: Value(true),
        sortOrder: Value(40),
      ),
      ExpenseCategoriesCompanion(
        id: Value('tickets_activities'),
        nameKey: Value('category_tickets_activities'),
        iconKey: Value('confirmation_number'),
        isDefault: Value(true),
        sortOrder: Value(50),
      ),
      ExpenseCategoriesCompanion(
        id: Value('shopping'),
        nameKey: Value('category_shopping'),
        iconKey: Value('shopping_bag'),
        isDefault: Value(true),
        sortOrder: Value(60),
      ),
      ExpenseCategoriesCompanion(
        id: Value('groceries'),
        nameKey: Value('category_groceries'),
        iconKey: Value('local_grocery_store'),
        isDefault: Value(true),
        sortOrder: Value(70),
      ),
      ExpenseCategoriesCompanion(
        id: Value('other'),
        nameKey: Value('category_other'),
        iconKey: Value('more_horiz'),
        isDefault: Value(true),
        sortOrder: Value(80),
      ),
    ];

    await batch((batch) {
      batch.insertAll(expenseCategories, defaults);
    });
  }
}
