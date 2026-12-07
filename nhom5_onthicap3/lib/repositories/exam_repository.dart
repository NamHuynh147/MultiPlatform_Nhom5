import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/exam.dart';
import 'package:nhom5_onthicap3/models/test_question.dart';
import 'package:nhom5_onthicap3/models/test_section.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class ExamRepository {
  /// Creates an exam together with all of its sections and question links.
  static Future<int> create(Exam exam) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      final values = exam.toMap()..remove('id');
      final examId = await txn.insert('tests', values);
      for (final section in exam.sections) {
        final sectionValues = section.toMap()
          ..remove('id')
          ..['test_id'] = examId;
        final sectionId = await txn.insert('test_sections', sectionValues);
        for (final testQuestion in section.questions) {
          final questionValues = testQuestion.toMap()
            ..remove('id')
            ..['section_id'] = sectionId;
          await txn.insert('test_questions', questionValues);
        }
      }
      return examId;
    });
  }

  static Future<Exam?> getById(int id, {bool includeSections = true}) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'tests',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    var exam = Exam.fromMap(rows.first);
    if (!includeSections) return exam;

    final sectionRows = await db.query(
      'test_sections',
      where: 'test_id = ?',
      whereArgs: [id],
      orderBy: 'section_order, id',
    );
    final sections = <TestSection>[];
    for (final sectionRow in sectionRows) {
      final section = TestSection.fromMap(sectionRow);
      final questionRows = await db.query(
        'test_questions',
        where: 'section_id = ?',
        whereArgs: [section.id],
        orderBy: 'question_order, id',
      );
      sections.add(
        TestSection(
          id: section.id,
          testId: section.testId,
          title: section.title,
          sectionOrder: section.sectionOrder,
          instructions: section.instructions,
          questions: questionRows.map(TestQuestion.fromMap).toList(),
        ),
      );
    }
    exam = Exam(
      id: exam.id,
      title: exam.title,
      testType: exam.testType,
      subjectId: exam.subjectId,
      examYear: exam.examYear,
      durationMinutes: exam.durationMinutes,
      description: exam.description,
      instructions: exam.instructions,
      isPublished: exam.isPublished,
      createdBy: exam.createdBy,
      createdAt: exam.createdAt,
      sections: sections,
    );
    return exam;
  }

  static Future<List<Exam>> getAll({
    int? subjectId,
    String? testType,
    bool publishedOnly = false,
  }) async {
    Database db = await DbHelper.instance.database;
    final conditions = <String>[];
    final args = <Object?>[];
    if (subjectId != null) {
      conditions.add('subject_id = ?');
      args.add(subjectId);
    }
    if (testType != null) {
      conditions.add('test_type = ?');
      args.add(testType);
    }
    if (publishedOnly) conditions.add('is_published = 1');
    final rows = await db.query(
      'tests',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'exam_year DESC, id DESC',
    );
    return rows.map(Exam.fromMap).toList();
  }

  static Future<int> update(Exam exam) async {
    if (exam.id == null) throw ArgumentError('Exam.id is required for update.');
    Database db = await DbHelper.instance.database;
    final values = exam.toMap()
      ..remove('id')
      ..remove('created_at');
    return await db.update(
      'tests',
      values,
      where: 'id = ?',
      whereArgs: [exam.id],
    );
  }

  static Future<int> setPublished(int examId, bool published) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'tests',
      {'is_published': published ? 1 : 0},
      where: 'id = ?',
      whereArgs: [examId],
    );
  }

  static Future<int> addSection(TestSection section) async {
    Database db = await DbHelper.instance.database;
    final values = section.toMap()..remove('id');
    return await db.insert('test_sections', values);
  }

  static Future<int> addQuestionToSection(TestQuestion question) async {
    Database db = await DbHelper.instance.database;
    final values = question.toMap()..remove('id');
    return await db.insert('test_questions', values);
  }

  static Future<int> removeQuestionFromSection(int testQuestionId) async {
    Database db = await DbHelper.instance.database;
    return await db.delete(
      'test_questions',
      where: 'id = ?',
      whereArgs: [testQuestionId],
    );
  }
}
