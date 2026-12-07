import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/subject.dart';
import 'package:nhom5_onthicap3/models/topic.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class SubjectRepository {
  static Future<int> create(Subject subject) async {
    Database db = await DbHelper.instance.database;
    final values = subject.toMap()..remove('id');
    return await db.insert('subjects', values);
  }

  static Future<Subject?> getById(int id) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'subjects',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Subject.fromMap(rows.first);
  }

  static Future<List<Subject>> getAll() async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query('subjects', orderBy: 'name COLLATE NOCASE');
    return rows.map(Subject.fromMap).toList();
  }

  static Future<int> update(Subject subject) async {
    if (subject.id == null) {
      throw ArgumentError('Subject.id is required for update.');
    }
    Database db = await DbHelper.instance.database;
    final values = subject.toMap()..remove('id');
    return await db.update(
      'subjects',
      values,
      where: 'id = ?',
      whereArgs: [subject.id],
    );
  }

  static Future<int> delete(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('subjects', where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> createTopic(Topic topic) async {
    Database db = await DbHelper.instance.database;
    final values = topic.toMap()..remove('id');
    return await db.insert('topics', values);
  }

  static Future<List<Topic>> getTopics(
    int subjectId, {
    int? parentTopicId,
  }) async {
    Database db = await DbHelper.instance.database;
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

  static Future<List<Topic>> getAllTopics(int subjectId) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'topics',
      where: 'subject_id = ?',
      whereArgs: [subjectId],
      orderBy: 'sort_order, name COLLATE NOCASE',
    );
    return rows.map(Topic.fromMap).toList();
  }

  static Future<int> updateTopic(Topic topic) async {
    if (topic.id == null) {
      throw ArgumentError('Topic.id is required for update.');
    }
    Database db = await DbHelper.instance.database;
    final values = topic.toMap()..remove('id');
    return await db.update(
      'topics',
      values,
      where: 'id = ?',
      whereArgs: [topic.id],
    );
  }

  static Future<int> deleteTopic(int id) async {
    Database db = await DbHelper.instance.database;
    return await db.delete('topics', where: 'id = ?', whereArgs: [id]);
  }
}
