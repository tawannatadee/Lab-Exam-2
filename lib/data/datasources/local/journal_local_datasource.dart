import '../../models/journal_model.dart';
import '../../../core/error/exceptions.dart';
import '../../../services/database_service.dart';
import 'package:flutter/foundation.dart';

abstract class JournalLocalDataSource {
  Future<List<JournalModel>> getAllJournals();
  Future<JournalModel> getJournalById(String id);
  Future<JournalModel> createJournal(JournalModel journal);
  Future<JournalModel> updateJournal(JournalModel journal);
  Future<void> deleteJournal(String id);
  Future<List<JournalModel>> searchJournals(String query);
  Future<List<JournalModel>> getJournalsByTag(String tag);

  // Offline features
  Future<List<JournalModel>> getOfflineJournals();
  Future<JournalModel> createOfflineJournal(JournalModel journal);
  Future<List<JournalModel>> getPendingSyncJournals();
  Future<void> markAsSynced(String id);
  Future<void> markForSync(String id);
  Future<bool> hasPendingSync();
}

class JournalLocalDataSourceImpl implements JournalLocalDataSource {
  final DatabaseService databaseService;

  JournalLocalDataSourceImpl(this.databaseService);

  @override
  Future<List<JournalModel>> getAllJournals() async {
    try {
      final data = await databaseService.query(
        'journals',
        orderBy: 'created_at DESC',
      );

      return data.map((item) => JournalModel.fromMap(item)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get all journals: $e');
    }
  }

  @override
  Future<JournalModel> getJournalById(String id) async {
    try {
      final data = await databaseService.query(
        'journals',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (data.isEmpty) {
        throw DatabaseException('Journal not found with id: $id');
      }

      return JournalModel.fromMap(data.first);
    } catch (e) {
      throw DatabaseException('Failed to get journal by id: $e');
    }
  }

  @override
  Future<JournalModel> createJournal(JournalModel journal) async {
    try {
      debugPrint('Datasource: Creating journal with tags: ${journal.tags}');
      final id = await databaseService.insert('journals', journal.toMap());
      return journal.copyWith(id: id.toString());
    } catch (e) {
      throw DatabaseException('Failed to create journal: $e');
    }
  }

  @override
  Future<JournalModel> updateJournal(JournalModel journal) async {
    try {
      debugPrint('Datasource: Updating journal with tags: ${journal.tags}');
      final count = await databaseService.update(
        'journals',
        journal.toMap(),
        where: 'id = ?',
        whereArgs: [journal.id],
      );

      if (count == 0) {
        throw DatabaseException('No journal updated with id: ${journal.id}');
      }

      return journal;
    } catch (e) {
      throw DatabaseException('Failed to update journal: $e');
    }
  }

  @override
  Future<void> deleteJournal(String id) async {
    try {
      final count = await databaseService.delete(
        'journals',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (count == 0) {
        throw DatabaseException('No journal deleted with id: $id');
      }
    } catch (e) {
      throw DatabaseException('Failed to delete journal: $e');
    }
  }

  @override
  Future<List<JournalModel>> searchJournals(String query) async {
    try {
      final data = await databaseService.query(
        'journals',
        where: 'title LIKE ? OR content LIKE ? OR summary LIKE ?',
        whereArgs: ['%$query%', '%$query%', '%$query%'],
        orderBy: 'created_at DESC',
      );

      return data.map((item) => JournalModel.fromMap(item)).toList();
    } catch (e) {
      throw DatabaseException('Failed to search journals: $e');
    }
  }

  @override
  Future<List<JournalModel>> getJournalsByTag(String tag) async {
    try {
      final data = await databaseService.query(
        'journals',
        where: 'tags LIKE ?',
        whereArgs: ['%$tag%'],
        orderBy: 'created_at DESC',
      );

      return data.map((item) => JournalModel.fromMap(item)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get journals by tag: $e');
    }
  }

  // Offline features implementation
  @override
  Future<List<JournalModel>> getOfflineJournals() async {
    try {
      final data = await databaseService.query(
        'journals',
        where: 'is_offline = ?',
        whereArgs: [1],
        orderBy: 'created_at DESC',
      );

      return data.map((item) => JournalModel.fromMap(item)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get offline journals: $e');
    }
  }

  @override
  Future<JournalModel> createOfflineJournal(JournalModel journal) async {
    try {
      final journalMap = journal.toMap();
      journalMap['is_offline'] = 1;
      journalMap['needs_sync'] = 1;
      journalMap['sync_status'] = 'pending';

      final id = await databaseService.insert('journals', journalMap);
      return journal.copyWith(id: id.toString());
    } catch (e) {
      throw DatabaseException('Failed to create offline journal: $e');
    }
  }

  @override
  Future<List<JournalModel>> getPendingSyncJournals() async {
    try {
      final data = await databaseService.query(
        'journals',
        where: 'needs_sync = ? AND sync_status = ?',
        whereArgs: [1, 'pending'],
        orderBy: 'created_at ASC',
      );

      return data.map((item) => JournalModel.fromMap(item)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get pending sync journals: $e');
    }
  }

  @override
  Future<void> markAsSynced(String id) async {
    try {
      await databaseService.update(
        'journals',
        {
          'needs_sync': 0,
          'sync_status': 'synced',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw DatabaseException('Failed to mark journal as synced: $e');
    }
  }

  @override
  Future<void> markForSync(String id) async {
    try {
      await databaseService.update(
        'journals',
        {
          'needs_sync': 1,
          'sync_status': 'pending',
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw DatabaseException('Failed to mark journal for sync: $e');
    }
  }

  @override
  Future<bool> hasPendingSync() async {
    try {
      final data = await databaseService.query(
        'journals',
        where: 'needs_sync = ? AND sync_status = ?',
        whereArgs: [1, 'pending'],
        limit: 1,
      );
      return data.isNotEmpty;
    } catch (e) {
      throw DatabaseException('Failed to check pending sync: $e');
    }
  }
}
