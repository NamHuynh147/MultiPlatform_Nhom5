import 'package:flutter/material.dart';

/// Một chuyên đề luyện tập của môn học.
class QuizTopic {
  final String name;
  final IconData? icon;

  QuizTopic({required this.name, this.icon});
}

/// Một môn thi tốt nghiệp THPT.
class QuizSubject {
  const QuizSubject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.topics,
    this.compulsory = false,
  });

  /// Mã môn, không chứa dấu '-' (dùng làm tiền tố cho id câu hỏi / flashcard).
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  /// Tên chuyên đề phải khớp với trường `topic` của câu hỏi.
  final List<QuizTopic> topics;

  /// Môn bắt buộc (Toán, Ngữ văn).
  final bool compulsory;
}
