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
    ExpensePhotos,
    Settlements,
    TripCurrencies,
    FundDeposits,
    FundHolderHistory,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'travelsplit'));

  /// Custom executor for tests (memory or temp file).
  AppDatabase.forExecutor(super.executor);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _seedDefaultCategories();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.addColumn(participants, participants.leftOn);
        await m.createTable(expensePhotos);
      }
      if (from < 3) {
        await m.addColumn(trips, trips.coverImagePath);
      }
      if (from < 4) {
        await m.addColumn(expenses, expenses.kind);
        await m.addColumn(settlements, settlements.currencyCode);
        await m.createTable(tripCurrencies);
        await customStatement('''
          UPDATE settlements
          SET currency_code = (
            SELECT currency_code FROM trips WHERE trips.id = settlements.trip_id
          )
        ''');
        await customStatement('''
          INSERT OR IGNORE INTO trip_currencies
            (trip_id, currency_code, symbol, currency_minor_unit, created_at)
          SELECT id, currency_code, NULL, currency_minor_unit, created_at
          FROM trips
        ''');
        await customStatement('''
          INSERT OR IGNORE INTO trip_currencies
            (trip_id, currency_code, symbol, currency_minor_unit, created_at)
          SELECT DISTINCT e.trip_id, e.currency_code, NULL, t.currency_minor_unit, e.created_at
          FROM expenses e
          INNER JOIN trips t ON t.id = e.trip_id
        ''');
      }
      if (from < 5) {
        await m.addColumn(trips, trips.fundingModel);
        await m.createTable(fundDeposits);
        // Recreate expenses so payer_participant_id can be nullable.
        await customStatement('PRAGMA foreign_keys = OFF');
        await customStatement('''
          CREATE TABLE expenses_new (
            id TEXT NOT NULL PRIMARY KEY,
            trip_id TEXT NOT NULL REFERENCES trips (id) ON DELETE CASCADE,
            title TEXT NOT NULL,
            amount_minor INTEGER NOT NULL,
            currency_code TEXT NOT NULL,
            expense_date TEXT NOT NULL,
            category_id TEXT NOT NULL REFERENCES expense_categories (id),
            payer_participant_id TEXT NULL REFERENCES participants (id),
            split_method TEXT NOT NULL,
            kind TEXT NOT NULL DEFAULT 'standard',
            note TEXT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await customStatement('''
          INSERT INTO expenses_new
          SELECT id, trip_id, title, amount_minor, currency_code, expense_date,
                 category_id, payer_participant_id, split_method, kind, note,
                 created_at, updated_at
          FROM expenses
        ''');
        await customStatement('DROP TABLE expenses');
        await customStatement('ALTER TABLE expenses_new RENAME TO expenses');
        await customStatement('PRAGMA foreign_keys = ON');
      }
      if (from < 6) {
        await m.addColumn(expenses, expenses.expenseTimeMinutes);
      }
      if (from < 7) {
        await m.createTable(fundHolderHistory);
      }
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
      batch.insertAll(expenseCategories, defaults, mode: InsertMode.insertOrIgnore);
    });
  }
}
