import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/question.dart';
import 'package:nhom5_onthicap3/models/question_option.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class QuestionRepository {
  /// Inserts a question and its options/accepted text answers in one transaction.
  static Future<int> create(Question question) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      final values = question.toMap()..remove('id');
      final questionId = await txn.insert('questions', values);
      for (final option in question.options) {
        final optionValues = option.toMap()
          ..remove('id')
          ..['question_id'] = questionId;
        await txn.insert('question_options', optionValues);
      }
      for (final answer in question.acceptedAnswers) {
        await txn.insert('question_text_answers', {
          'question_id': questionId,
          'accepted_answer': answer,
        });
      }
      return questionId;
    });
  }

  static Future<Question?> getById(
    int id, {
    bool includeArchived = true,
  }) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'questions',
      where: includeArchived ? 'id = ?' : "id = ? AND status = 'published'",
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final optionRows = await db.query(
      'question_options',
      where: 'question_id = ?',
      whereArgs: [id],
      orderBy: 'sort_order, id',
    );
    final answerRows = await db.query(
      'question_text_answers',
      where: 'question_id = ?',
      whereArgs: [id],
      orderBy: 'id',
    );

    return Question.fromMap(rows.first).copyWithData(
      options: optionRows.map(QuestionOption.fromMap).toList(),
      acceptedAnswers: answerRows
          .map((row) => row['accepted_answer'] as String)
          .toList(),
    );
  }

  static Future<List<Question>> getQuestions({
    int? subjectId,
    int? topicId,
    String? difficulty,
    String? status,
    int limit = 50,
    int offset = 0,
  }) async {
    Database db = await DbHelper.instance.database;
    final conditions = <String>[];
    final args = <Object?>[];
    if (subjectId != null) {
      conditions.add('subject_id = ?');
      args.add(subjectId);
    }
    if (topicId != null) {
      conditions.add('topic_id = ?');
      args.add(topicId);
    }
    if (difficulty != null) {
      conditions.add('difficulty = ?');
      args.add(difficulty);
    }
    if (status != null) {
      conditions.add('status = ?');
      args.add(status);
    }
    final rows = await db.query(
      'questions',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map(Question.fromMap).toList();
  }

  /// Updates the question's columns only. Options and accepted answers are
  /// deliberately managed separately to avoid deleting option IDs used by
  /// historical attempt records.
  static Future<int> update(Question question) async {
    if (question.id == null) {
      throw ArgumentError('Question.id is required for update.');
    }
    Database db = await DbHelper.instance.database;
    final values = question.toMap()
      ..remove('id')
      ..remove('created_at');
    values['updated_at'] = DateTime.now().toIso8601String();
    return await db.update(
      'questions',
      values,
      where: 'id = ?',
      whereArgs: [question.id],
    );
  }

  static Future<int> publish(int questionId) async {
    final question = await getById(questionId);
    if (question == null) {
      throw StateError('Question $questionId does not exist.');
    }
    final correctCount = question.options
        .where((option) => option.isCorrect)
        .length;

    switch (question.questionType) {
      case 'single_choice':
        if (question.options.length < 2 || correctCount != 1) {
          throw StateError(
            'A single-choice question needs at least two options and exactly one correct option.',
          );
        }
        break;
      case 'multiple_choice':
        if (question.options.length < 2 || correctCount < 1) {
          throw StateError(
            'A multiple-choice question needs at least two options and one or more correct options.',
          );
        }
        break;
      case 'true_false':
        if (question.options.length != 2 || correctCount != 1) {
          throw StateError(
            'A true/false question needs exactly two options and exactly one correct option.',
          );
        }
        break;
      case 'short_answer':
        if (question.acceptedAnswers.isEmpty) {
          throw StateError(
            'A short-answer question needs at least one accepted answer.',
          );
        }
        break;
      default:
        throw StateError('Unsupported question type: ${question.questionType}');
    }
    return _setStatus(questionId, 'published');
  }

  static Future<int> archive(int questionId) =>
      _setStatus(questionId, 'archived');

  static Future<int> saveAsDraft(int questionId) =>
      _setStatus(questionId, 'draft');

  static Future<int> _setStatus(int id, String status) async {
    Database db = await DbHelper.instance.database;
    return await db.update(
      'questions',
      {'status': status, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> addOption(QuestionOption option) async {
    Database db = await DbHelper.instance.database;
    final values = option.toMap()..remove('id');
    return await db.insert('question_options', values);
  }

  static Future<int> updateOption(QuestionOption option) async {
    if (option.id == null) {
      throw ArgumentError('Option.id is required for update.');
    }
    Database db = await DbHelper.instance.database;
    final values = option.toMap()
      ..remove('id')
      ..remove('question_id');
    return await db.update(
      'question_options',
      values,
      where: 'id = ? AND question_id = ?',
      whereArgs: [option.id, option.questionId],
    );
  }

  static Future<int> deleteOption(
    int optionId, {
    required int questionId,
  }) async {
    Database db = await DbHelper.instance.database;
    final usedRows = await db.query(
      'attempt_selected_options',
      columns: ['option_id'],
      where: 'question_id = ? AND option_id = ?',
      whereArgs: [questionId, optionId],
      limit: 1,
    );
    if (usedRows.isNotEmpty) {
      throw StateError(
        'This option is referenced by an attempt and cannot be deleted.',
      );
    }
    return await db.delete(
      'question_options',
      where: 'id = ? AND question_id = ?',
      whereArgs: [optionId, questionId],
    );
  }

  static Future<int> addAcceptedAnswer(
    int questionId,
    String acceptedAnswer,
  ) async {
    Database db = await DbHelper.instance.database;
    return await db.insert('question_text_answers', {
      'question_id': questionId,
      'accepted_answer': acceptedAnswer,
    });
  }

  static Future<int> deleteAcceptedAnswer(int answerId) async {
    Database db = await DbHelper.instance.database;
    return await db.delete(
      'question_text_answers',
      where: 'id = ?',
      whereArgs: [answerId],
    );
  }
}

extension on Question {
  Question copyWithData({
    List<QuestionOption>? options,
    List<String>? acceptedAnswers,
  }) => Question(
    id: id,
    subjectId: subjectId,
    topicId: topicId,
    questionType: questionType,
    content: content,
    explanation: explanation,
    difficulty: difficulty,
    status: status,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt,
    options: options ?? this.options,
    acceptedAnswers: acceptedAnswers ?? this.acceptedAnswers,
  );
}
