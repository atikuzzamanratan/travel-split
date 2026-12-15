import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/mappers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/ids/id_generator.dart';
import 'package:travelsplit/features/expenses/domain/expense_photo.dart';
import 'package:travelsplit/features/expenses/domain/expense_photo_repository.dart';

final class DriftExpensePhotoRepository implements ExpensePhotoRepository {
  DriftExpensePhotoRepository(
    this._db, {
    IdGenerator idGenerator = const IdGenerator(),
  }) : _ids = idGenerator;

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Future<Result<List<ExpensePhoto>>> listByExpense(String expenseId) async {
    try {
      final rows =
          await (_db.select(_db.expensePhotos)
                ..where((t) => t.expenseId.equals(expenseId))
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();
      return Success([for (final row in rows) mapExpensePhoto(row)]);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not load expense photos.', cause: error),
      );
    }
  }

  @override
  Future<Result<ExpensePhoto>> addFromPath({
    required String expenseId,
    required String sourcePath,
  }) async {
    try {
      final existing = await (_db.select(
        _db.expensePhotos,
      )..where((t) => t.expenseId.equals(expenseId))).get();
      if (existing.length >= ExpensePhotoLimits.maxPerExpense) {
        return const Failure(
          ValidationFailure('Maximum of 2 photos per expense.'),
        );
      }

      final expense = await (_db.select(
        _db.expenses,
      )..where((e) => e.id.equals(expenseId))).getSingleOrNull();
      if (expense == null) {
        return const Failure(NotFoundFailure('Expense not found.'));
      }

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'expense_photos', expenseId));
      await dir.create(recursive: true);

      final id = _ids.next();
      final ext = p.extension(sourcePath).isEmpty
          ? '.jpg'
          : p.extension(sourcePath);
      final destPath = p.join(dir.path, '$id$ext');
      await File(sourcePath).copy(destPath);

      final now = DateTime.now().toUtc();
      await _db
          .into(_db.expensePhotos)
          .insert(
            ExpensePhotosCompanion.insert(
              id: id,
              expenseId: expenseId,
              localPath: destPath,
              createdAt: now,
              sortOrder: Value(existing.length),
            ),
          );

      final row = await (_db.select(
        _db.expensePhotos,
      )..where((t) => t.id.equals(id))).getSingle();
      return Success(mapExpensePhoto(row));
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not save expense photo.', cause: error),
      );
    }
  }

  @override
  Future<Result<void>> delete(String photoId) async {
    try {
      final row = await (_db.select(
        _db.expensePhotos,
      )..where((t) => t.id.equals(photoId))).getSingleOrNull();
      if (row == null) {
        return const Failure(NotFoundFailure('Photo not found.'));
      }
      await (_db.delete(
        _db.expensePhotos,
      )..where((t) => t.id.equals(photoId))).go();
      final file = File(row.localPath);
      if (await file.exists()) {
        await file.delete();
      }
      return const Success(null);
    } on Object catch (error) {
      return Failure(
        StorageFailure('Could not delete expense photo.', cause: error),
      );
    }
  }
}
