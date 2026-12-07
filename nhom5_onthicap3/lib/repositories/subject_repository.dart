import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import '../models/subject.dart';
import '../models/topic.dart';

class SubjectRepository {
  SubjectRepository({DbHelper? dbHelper})
    : _dbHelper = dbHelper ?? DbHelper.instance;
  final DbHelper _dbHelper;

  Future<int> create(Subject subject) async {
    final db = await _dbHelper.database;
    final values = subject.toMap()..remove('id');
    return db.insert('subjects', values);
  }

  Future<Subject?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'subjects',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Subject.fromMap(rows.first);
  }

  Future<List<Subject>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query('subjects', orderBy: 'name COLLATE NOCASE');
    return rows.map(Subject.fromMap).toList();
  }

  Future<int> update(Subject subject) async {
    if (subject.id == null)
      throw ArgumentError('Subject.id is required for update.');
    final db = await _dbHelper.database;
    final values = subject.toMap()..remove('id');
    return db.update(
      'subjects',
      values,
      where: 'id = ?',
      whereArgs: [subject.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createTopic(Topic topic) async {
    final db = await _dbHelper.database;
    final values = topic.toMap()..remove('id');
    return db.insert('topics', values);
  }

  Future<List<Topic>> getTopics(int subjectId, {int? parentTopicId}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'topics',
      where: parentTopicId == null
          ? 'subject_id = ? AND parent_topic_id IS NULL'
          : 'subject_id = ? AND parent_topic_id = ?',
      whereArgs: parentTopicId == null
          ? [subjectId]
          : [subjectId, parentTopicId],
      orderBy: 'sort_order, name COLLATE NOCASE',
    );
    return rows.map(Topic.fromMap).toList();
  }

  Future<List<Topic>> getAllTopics(int subjectId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'topics',
      where: 'subject_id = ?',
      whereArgs: [subjectId],
      orderBy: 'sort_order, name COLLATE NOCASE',
    );
    return rows.map(Topic.fromMap).toList();
  }

  Future<int> updateTopic(Topic topic) async {
    if (topic.id == null)
      throw ArgumentError('Topic.id is required for update.');
    final db = await _dbHelper.database;
    final values = topic.toMap()..remove('id');
    return db.update('topics', values, where: 'id = ?', whereArgs: [topic.id]);
  }

  Future<int> deleteTopic(int id) async {
    final db = await _dbHelper.database;
    return db.delete('topics', where: 'id = ?', whereArgs: [id]);
  }
}
