import 'package:flutter/material.dart';

import 'package:nhom5_onthicap3/models/quiz_subject.dart';

/// Các môn có thể thi tốt nghiệp THPT. Toán và Ngữ văn là bắt buộc,
/// thí sinh chọn thêm 2 môn tự chọn.
final List<QuizSubject> kSubjects = [
  QuizSubject(
    id: 'toan',
    name: 'Toán',
    icon: Icons.functions,
    color: const Color(0xFF3F51B5),
    compulsory: true,
    topics: [
      QuizTopic(name: 'Hàm số và đạo hàm', icon: Icons.show_chart),
      QuizTopic(name: 'Mũ – Logarit'),
      QuizTopic(name: 'Nguyên hàm – Tích phân', icon: Icons.functions),
      QuizTopic(name: 'Hình học không gian', icon: Icons.view_in_ar),
      QuizTopic(name: 'Tọa độ Oxyz', icon: Icons.grid_3x3),
      QuizTopic(name: 'Xác suất', icon: Icons.casino),
    ],
  ),
  QuizSubject(
    id: 'van',
    name: 'Ngữ văn',
    icon: Icons.menu_book,
    color: Color(0xFFC2185B),
    compulsory: true,
    topics: [
      QuizTopic(name: 'Thơ', icon: Icons.edit_note),
      QuizTopic(name: 'Truyện – Kí', icon: Icons.auto_stories),
      QuizTopic(name: 'Văn bản nghị luận', icon: Icons.campaign),
    ],
  ),
  QuizSubject(
    id: 'anh',
    name: 'Tiếng Anh',
    icon: Icons.translate,
    color: Color(0xFF00897B),
    topics: [
      QuizTopic(name: 'Ngữ pháp', icon: Icons.rule),
      QuizTopic(name: 'Từ vựng', icon: Icons.abc),
      QuizTopic(name: 'Cấu trúc câu', icon: Icons.format_quote),
    ],
  ),
  QuizSubject(
    id: 'ly',
    name: 'Vật lí',
    icon: Icons.bolt,
    color: Color.fromARGB(253, 251, 161, 83),
    topics: [
      QuizTopic(name: 'Dao động cơ', icon: Icons.waves),
      QuizTopic(name: 'Sóng cơ', icon: Icons.graphic_eq),
      QuizTopic(name: 'Điện xoay chiều', icon: Icons.electric_bolt),
      QuizTopic(name: 'Khí lí tưởng', icon: Icons.air),
      QuizTopic(name: 'Từ trường', icon: Icons.filter_tilt_shift),
      QuizTopic(name: 'Hạt nhân', icon: Icons.scatter_plot),
    ],
  ),
  QuizSubject(
    id: 'hoa',
    name: 'Hóa học',
    icon: Icons.science,
    color: Color(0xFF7B1FA2),
    topics: [
      QuizTopic(name: 'Este – Lipit', icon: Icons.opacity),
      QuizTopic(name: 'Cacbohiđrat', icon: Icons.grain),
      QuizTopic(name: 'Amin – Amino axit', icon: Icons.biotech),
      QuizTopic(name: 'Polime', icon: Icons.hub),
      QuizTopic(name: 'Đại cương kim loại', icon: Icons.construction),
    ],
  ),
  QuizSubject(
    id: 'sinh',
    name: 'Sinh học',
    icon: Icons.eco,
    color: Color(0xFF388E3C),
    topics: [
      QuizTopic(name: 'Di truyền phân tử', icon: Icons.biotech),
      QuizTopic(name: 'Quy luật di truyền', icon: Icons.account_tree),
      QuizTopic(name: 'Di truyền quần thể', icon: Icons.groups),
      QuizTopic(name: 'Đột biến', icon: Icons.change_circle),
      QuizTopic(name: 'Sinh thái học', icon: Icons.eco),
    ],
  ),
  QuizSubject(
    id: 'su',
    name: 'Lịch sử',
    icon: Icons.account_balance,
    color: Color(0xFF6D4C41),
    topics: [
      QuizTopic(name: 'Thế giới sau 1945', icon: Icons.public),
      QuizTopic(name: 'Cách mạng tháng Tám', icon: Icons.flag),
      QuizTopic(name: 'Kháng chiến chống Pháp', icon: Icons.shield),
      QuizTopic(name: 'Kháng chiến chống Mĩ', icon: Icons.military_tech),
      QuizTopic(name: 'Đổi mới', icon: Icons.auto_graph),
    ],
  ),
  QuizSubject(
    id: 'dia',
    name: 'Địa lí',
    icon: Icons.public,
    color: Color(0xFF0288D1),
    topics: [
      QuizTopic(name: 'Địa lí tự nhiên', icon: Icons.terrain),
      QuizTopic(name: 'Địa lí dân cư', icon: Icons.groups),
      QuizTopic(name: 'Địa lí kinh tế', icon: Icons.bar_chart),
      QuizTopic(name: 'Biển đảo', icon: Icons.sailing),
    ],
  ),
  QuizSubject(
    id: 'gdktpl',
    name: 'GD Kinh tế & Pháp luật',
    icon: Icons.gavel,
    color: Color(0xFFD84315),
    topics: [
      QuizTopic(name: 'Kinh tế thị trường', icon: Icons.storefront),
      QuizTopic(name: 'Thuế và bảo hiểm', icon: Icons.receipt_long),
      QuizTopic(name: 'Pháp luật và công dân', icon: Icons.gavel),
    ],
  ),
  QuizSubject(
    id: 'tin',
    name: 'Tin học',
    icon: Icons.computer,
    color: Color(0xFF455A64),
    topics: [
      QuizTopic(name: 'Mạng máy tính', icon: Icons.lan),
      QuizTopic(name: 'Cơ sở dữ liệu', icon: Icons.storage),
      QuizTopic(name: 'Trí tuệ nhân tạo', icon: Icons.smart_toy),
      QuizTopic(name: 'HTML & CSS', icon: Icons.web),
    ],
  ),
];

QuizSubject subjectById(String id) => kSubjects.firstWhere((s) => s.id == id);
