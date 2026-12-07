import 'package:nhom5_onthicap3/helpers/db_helper.dart';
import 'package:nhom5_onthicap3/models/attempt_answer.dart';
import 'package:nhom5_onthicap3/models/test_attempt.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class AttemptRepository {
  /// Starts a new attempt and calculates the maximum possible score.
  static Future<int> startAttempt({
    required int userId,
    required int examId,
  }) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      final examRows = await txn.query(
        'tests',
        where: 'id = ?',
        whereArgs: [examId],
        limit: 1,
      );
      if (examRows.isEmpty) throw StateError('Exam $examId does not exist.');
      if ((examRows.first['is_published'] as num? ?? 0) != 1) {
        throw StateError('This exam is not published.');
      }
      final numberRows = await txn.rawQuery(
        'SELECT COALESCE(MAX(attempt_number), 0) + 1 AS next_number '
        'FROM test_attempts WHERE user_id = ? AND test_id = ?',
        [userId, examId],
      );
      final nextNumber = numberRows.first['next_number'] as int;
      final scoreRows = await txn.rawQuery(
        'SELECT COALESCE(SUM(tq.points), 0) AS max_score '
        'FROM test_sections ts JOIN test_questions tq ON tq.section_id = ts.id '
        'WHERE ts.test_id = ?',
        [examId],
      );
      final maxScore = (scoreRows.first['max_score'] as num).toDouble();
      return txn.insert('test_attempts', {
        'user_id': userId,
        'test_id': examId,
        'attempt_number': nextNumber,
        'status': 'in_progress',
        'max_score': maxScore,
      });
    });
  }

  /// Saves or replaces a student's response to one question in an active attempt.
  static Future<int> saveAnswer(AttemptAnswer answer) async {
    Database db = await DbHelper.instance.database;
    return await db.transaction((txn) async {
      final attemptRows = await txn.query(
        'test_attempts',
        columns: ['status', 'test_id'],
        where: 'id = ?',
        whereArgs: [answer.attemptId],
        limit: 1,
      );
      if (attemptRows.isEmpty) throw StateError('Attempt does not exist.');
      if (attemptRows.first['status'] != 'in_progress') {
        throw StateError(
          'Answers can only be changed while an attempt is in progress.',
        );
      }

      // Ensure this question is actually part of the exam being attempted.
      final membershipRows = await txn.rawQuery(
        'SELECT ts.test_id, tq.question_id '
        'FROM test_questions tq '
        'JOIN test_sections ts ON ts.id = tq.section_id '
        'WHERE tq.id = ?',
        [answer.testQuestionId],
      );
      if (membershipRows.isEmpty ||
          membershipRows.first['test_id'] != attemptRows.first['test_id'] ||
          membershipRows.first['question_id'] != answer.questionId) {
        throw StateError(
          'This question does not belong to the current exam attempt.',
        );
      }

      final existingRows = await txn.query(
        'attempt_answers',
        columns: ['id'],
        where: 'attempt_id = ? AND test_question_id = ?',
        whereArgs: [answer.attemptId, answer.testQuestionId],
        limit: 1,
      );

      late final int answerId;
      final values = answer.toMap()
        ..remove('id')
        ..remove('is_correct')
        ..['score_awarded'] = 0;
      if (existingRows.isEmpty) {
        answerId = await txn.insert('attempt_answers', values);
      } else {
        answerId = existingRows.first['id'] as int;
        await txn.update(
          'attempt_answers',
          values,
          where: 'id = ?',
          whereArgs: [answerId],
        );
        await txn.delete(
          'attempt_selected_options',
          where: 'attempt_answer_id = ?',
          whereArgs: [answerId],
        );
      }

      for (final optionId in answer.selectedOptionIds.toSet()) {
        await txn.insert('attempt_selected_options', {
          'attempt_answer_id': answerId,
          'question_id': answer.questionId,
          'option_id': optionId,
        });
      }
      return answerId;
    });
  }

  static Future<TestAttempt?> getAttemptById(int id) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'test_attempts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : TestAttempt.fromMap(rows.first);
  }

  static Future<List<TestAttempt>> getUserAttempts(
    int userId, {
    int? examId,
  }) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'test_attempts',
      where: examId == null ? 'user_id = ?' : 'user_id = ? AND test_id = ?',
      whereArgs: examId == null ? [userId] : [userId, examId],
      orderBy: 'started_at DESC, id DESC',
    );
    return rows.map(TestAttempt.fromMap).toList();
  }

  static Future<List<AttemptAnswer>> getAnswers(int attemptId) async {
    Database db = await DbHelper.instance.database;
    final rows = await db.query(
      'attempt_answers',
      where: 'attempt_id = ?',
      whereArgs: [attemptId],
      orderBy: 'id',
    );
    final answers = <AttemptAnswer>[];
    for (final row in rows) {
      final answerId = row['id'] as int;
      final selectedRows = await db.query(
        'attempt_selected_options',
        columns: ['option_id'],
        where: 'attempt_answer_id = ?',
        whereArgs: [answerId],
      );
      answers.add(
        AttemptAnswer.fromMap(
          row,
          selectedOptionIds: selectedRows
              .map((r) => r['option_id'] as int)
              .toList(),
        ),
      );
    }
    return answers;
  }

  /// Grades the current attempt using the answer key stored in the question bank.
  /// Single/multiple choice and true/false are all-or-nothing; short answers
  /// are compared case-insensitively after trimming whitespace.
  static Future<TestAttempt> submitAndGrade(
    int attemptId, {
    int? timeSpentSeconds,
  }) async {
    Database db = await DbHelper.instance.database;
    await db.transaction((txn) async {
      final attemptRows = await txn.query(
        'test_attempts',
        where: 'id = ?',
        whereArgs: [attemptId],
        limit: 1,
      );
      if (attemptRows.isEmpty) throw StateError('Attempt does not exist.');
      final attempt = attemptRows.first;
      if (attempt['status'] != 'in_progress') {
        throw StateError('This attempt has already been submitted.');
      }

      final answerRows = await txn.rawQuery(
        'SELECT aa.id, aa.question_id, aa.answer_text, tq.points, q.question_type '
        'FROM attempt_answers aa '
        'JOIN test_questions tq ON tq.id = aa.test_question_id '
        'JOIN questions q ON q.id = aa.question_id '
        'WHERE aa.attempt_id = ?',
        [attemptId],
      );

      double totalScore = 0;
      for (final answer in answerRows) {
        final answerId = answer['id'] as int;
        final questionId = answer['question_id'] as int;
        final type = answer['question_type'] as String;
        final points = (answer['points'] as num).toDouble();
        var isCorrect = false;

        if (type == 'short_answer') {
          final acceptedRows = await txn.query(
            'question_text_answers',
            columns: ['accepted_answer'],
            where: 'question_id = ?',
            whereArgs: [questionId],
          );
          final submitted = (answer['answer_text'] as String? ?? '')
              .trim()
              .toLowerCase();
          isCorrect =
              submitted.isNotEmpty &&
              acceptedRows.any(
                (row) =>
                    (row['accepted_answer'] as String).trim().toLowerCase() ==
                    submitted,
              );
        } else {
          final correctRows = await txn.query(
            'question_options',
            columns: ['id'],
            where: 'question_id = ? AND is_correct = 1',
            whereArgs: [questionId],
          );
          final selectedRows = await txn.query(
            'attempt_selected_options',
            columns: ['option_id'],
            where: 'attempt_answer_id = ?',
            whereArgs: [answerId],
          );
          final correctIds = correctRows.map((r) => r['id'] as int).toSet();
          final selectedIds = selectedRows
              .map((r) => r['option_id'] as int)
              .toSet();
          isCorrect =
              correctIds.isNotEmpty &&
              selectedIds.length == correctIds.length &&
              selectedIds.containsAll(correctIds);
        }

        final awarded = isCorrect ? points : 0.0;
        totalScore += awarded;
        await txn.update(
          'attempt_answers',
          {'is_correct': isCorrect ? 1 : 0, 'score_awarded': awarded},
          where: 'id = ?',
          whereArgs: [answerId],
        );
      }

      final maxRows = await txn.rawQuery(
        'SELECT COALESCE(SUM(tq.points), 0) AS max_score '
        'FROM test_sections ts JOIN test_questions tq ON tq.section_id = ts.id '
        'WHERE ts.test_id = ?',
        [attempt['test_id']],
      );
      final maxScore = (maxRows.first['max_score'] as num).toDouble();
      await txn.update(
        'test_attempts',
        {
          'status': 'graded',
          'submitted_at': DateTime.now().toIso8601String(),
          'total_score': totalScore,
          'max_score': maxScore,
          'time_spent_seconds': timeSpentSeconds,
        },
        where: 'id = ?',
        whereArgs: [attemptId],
      );
    });

    final result = await getAttemptById(attemptId);
    if (result == null) throw StateError('Unable to load graded attempt.');
    return result;
  }
}
