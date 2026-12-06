import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

class DbHelper {
  DbHelper._init();
  static DbHelper instance = DbHelper._init();
  Database? _database;

  Future<void> _createDb(Database db) async {
    // 1. Bảng người dùng (users)
    await db.execute("""
      CREATE TABLE users (
        id INTEGER PRIMARY KEY,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'student'
            CHECK (role IN ('student', 'teacher', 'admin')),
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    """);

    await db.execute("""
      INSERT INTO users (id, full_name, email, password_hash, role) VALUES
      (1, 'Nguyễn Văn An', 'admin@eduvn.edu.vn', '\$2b\$10\$hhi9HRd6xO4zrMxYYUF0KeOmzYYyDoH83roasCUEETrVunAcGebxO', 'admin'),
      (2, 'Trần Thị Minh Châu', 'chau.ttm@eduvn.edu.vn', '\$2b\$10\$V6PyfVu8o1GWIaDKxy1Cyu/c8grQQPjKYTu3v44QkTCslZqRbPHXy', 'teacher'),
      (3, 'Lê Hoàng Nam', 'nam.lh@eduvn.edu.vn', '\$2b\$10\$fdRzY7saDR6vU1Q9xBP65uONIvzZTq7LVfZw6Jxpzn.0G4jA0Hwxm', 'student');
    """);

    // 2. Bảng môn học & chuyên đề (subjects, topics)
    await db.execute("""
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY,
        code TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        description TEXT
      );
    """);

    await db.execute("""
      INSERT INTO subjects (id, code, name, description) VALUES
      (1, 'TOAN12', 'Toán học 12', 'Chương trình Toán lớp 12 ôn thi tốt nghiệp THPT Quốc gia'),
      (2, 'TINHOC', 'Tin học & Cơ sở dữ liệu', 'Kiến thức nền tảng về SQL, thiết kế CSDL và lập trình');
    """);

    await db.execute("""
      CREATE TABLE topics (
        id INTEGER PRIMARY KEY,
        subject_id INTEGER NOT NULL,
        parent_topic_id INTEGER,
        name TEXT NOT NULL,
        description TEXT,
        sort_order INTEGER DEFAULT 0,

        FOREIGN KEY (subject_id)
            REFERENCES subjects(id) ON DELETE CASCADE,

        FOREIGN KEY (parent_topic_id)
            REFERENCES topics(id) ON DELETE CASCADE
      );
    """);

    await db.execute("""
      INSERT INTO topics (id, subject_id, parent_topic_id, name, description, sort_order) VALUES
      (1, 1, NULL, 'Giải tích', 'Chuyên đề hàm số, đạo hàm, nguyên hàm và tích phân', 1),
      (2, 1, 1, 'Ứng dụng đạo hàm', 'Khảo sát sự biến thiên, cực trị và giá trị lớn nhất - nhỏ nhất', 1),
      (3, 2, NULL, 'Cơ sở dữ liệu quan hệ', 'Mô hình quan hệ, khóa chính, khóa ngoại và truy vấn SQL', 1);
    """);

    // 3. Ngân hàng câu hỏi (questions, question_options, question_text_answers)
    await db.execute("""
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY,
        subject_id INTEGER NOT NULL,
        topic_id INTEGER,
        question_type TEXT NOT NULL
            CHECK (question_type IN (
                'single_choice',
                'multiple_choice',
                'true_false',
                'short_answer',
                'essay'
            )),
        content TEXT NOT NULL,
        explanation TEXT,
        difficulty TEXT DEFAULT 'medium'
            CHECK (difficulty IN ('easy', 'medium', 'hard')),
        status TEXT NOT NULL DEFAULT 'draft'
            CHECK (status IN ('draft', 'published', 'archived')),
        created_by INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,

        FOREIGN KEY (subject_id) REFERENCES subjects(id),
        FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE SET NULL,
        FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
      );
    """);

    await db.execute("""
      INSERT INTO questions (id, subject_id, topic_id, question_type, content, explanation, difficulty, status, created_by) VALUES
      (1, 1, 2, 'single_choice',
       'Đạo hàm của hàm số y = x³ - 3x + 2 trên tập số thực ℝ là biểu thức nào sau đây?',
       'Áp dụng công thức (xⁿ)'' = n·xⁿ⁻¹, ta có y'' = 3x² - 3.',
       'easy', 'published', 2),
      (2, 2, 3, 'multiple_choice',
       'Những câu lệnh SQL nào sau đây thuộc nhóm DDL (Data Definition Language - Ngôn ngữ định nghĩa dữ liệu)?',
       'CREATE TABLE và ALTER TABLE dùng để định nghĩa/thay đổi cấu trúc bảng (DDL); SELECT và INSERT thuộc nhóm DQL/DML.',
       'medium', 'published', 2),
      (3, 2, 3, 'true_false',
       'Trong SQLite, ràng buộc khóa ngoại (FOREIGN KEY) mặc định luôn được kích hoạt tự động mà không cần chạy lệnh PRAGMA.',
       'Sai. SQLite tắt kiểm tra khóa ngoại theo mặc định để tương thích ngược; cần chạy PRAGMA foreign_keys = ON.',
       'easy', 'published', 2),
      (4, 1, 2, 'short_answer',
       'Giá trị cực đại của hàm số y = -x² + 4x + 1 bằng bao nhiêu?',
       'Ta có y'' = -2x + 4 = 0 ⇔ x = 2. Thay x = 2 vào hàm số được y(2) = -4 + 8 + 1 = 5.',
       'medium', 'published', 2);
    """);

    await db.execute("""
      CREATE TABLE question_options (
        id INTEGER PRIMARY KEY,
        question_id INTEGER NOT NULL,
        option_label TEXT NOT NULL,
        content TEXT NOT NULL,
        is_correct INTEGER NOT NULL DEFAULT 0
            CHECK (is_correct IN (0, 1)),
        sort_order INTEGER DEFAULT 0,

        FOREIGN KEY (question_id)
            REFERENCES questions(id) ON DELETE CASCADE,

        UNIQUE (question_id, option_label),
        UNIQUE (question_id, id)
      );
    """);

    await db.execute("""
      INSERT INTO question_options (id, question_id, option_label, content, is_correct, sort_order) VALUES
      (1, 1, 'A', 'y'' = 3x² - 3', 1, 1),
      (2, 1, 'B', 'y'' = 3x² + 3', 0, 2),
      (3, 1, 'C', 'y'' = x² - 3', 0, 3),
      (4, 1, 'D', 'y'' = 3x - 3', 0, 4),
      (5, 2, 'A', 'CREATE TABLE', 1, 1),
      (6, 2, 'B', 'ALTER TABLE', 1, 2),
      (7, 2, 'C', 'SELECT', 0, 3),
      (8, 2, 'D', 'INSERT INTO', 0, 4),
      (9, 3, 'A', 'Đúng', 0, 1),
      (10, 3, 'B', 'Sai', 1, 2);
    """);

    await db.execute("""
      CREATE TABLE question_text_answers (
        id INTEGER PRIMARY KEY,
        question_id INTEGER NOT NULL,
        accepted_answer TEXT NOT NULL,

        FOREIGN KEY (question_id)
            REFERENCES questions(id) ON DELETE CASCADE
      );
    """);

    await db.execute("""
      INSERT INTO question_text_answers (id, question_id, accepted_answer) VALUES
      (1, 4, '5'),
      (2, 4, '5.0');
    """);

    // 4. Đề thi & cấu trúc đề (tests, test_sections, test_questions)
    await db.execute("""
      CREATE TABLE tests (
        id INTEGER PRIMARY KEY,
        title TEXT NOT NULL,
        test_type TEXT NOT NULL
            CHECK (test_type IN ('official', 'mock', 'practice')),
        subject_id INTEGER,
        exam_year INTEGER,
        duration_minutes INTEGER,
        description TEXT,
        instructions TEXT,
        is_published INTEGER NOT NULL DEFAULT 0
            CHECK (is_published IN (0, 1)),
        created_by INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,

        FOREIGN KEY (subject_id) REFERENCES subjects(id),
        FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL
      );
    """);

    await db.execute("""
      INSERT INTO tests (id, title, test_type, subject_id, exam_year, duration_minutes, description, instructions, is_published, created_by) VALUES
      (1, 'Đề thi thử THPT Quốc Gia - Môn Toán 12', 'mock', 1, 2026, 90,
       'Đề kiểm tra tổng hợp chuyên đề Giải tích và Ứng dụng đạo hàm',
       'Thí sinh hoàn thành đầy đủ cả phần trắc nghiệm và phần trả lời ngắn trước khi nộp bài.',
       1, 2),
      (2, 'Bài luyện tập SQL & Cơ sở dữ liệu', 'practice', 2, 2026, 30,
       'Ôn tập các nhóm lệnh SQL và ràng buộc toàn vẹn trong SQLite',
       'Chọn tất cả đáp án đúng đối với câu hỏi nhiều lựa chọn.',
       1, 2);
    """);

    await db.execute("""
      CREATE TABLE test_sections (
        id INTEGER PRIMARY KEY,
        test_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        section_order INTEGER NOT NULL,
        instructions TEXT,

        FOREIGN KEY (test_id)
            REFERENCES tests(id) ON DELETE CASCADE,

        UNIQUE (test_id, section_order)
      );
    """);

    await db.execute("""
      INSERT INTO test_sections (id, test_id, title, section_order, instructions) VALUES
      (1, 1, 'Phần I: Trắc nghiệm một lựa chọn', 1, 'Chọn một phương án đúng nhất cho mỗi câu hỏi.'),
      (2, 1, 'Phần II: Câu hỏi trả lời ngắn', 2, 'Điền kết quả số chính xác vào ô trả lời.'),
      (3, 2, 'Phần I: Kiến thức SQL nền tảng', 1, 'Trả lời các câu hỏi lý thuyết về SQL và SQLite.');
    """);

    await db.execute("""
      CREATE TABLE test_questions (
        id INTEGER PRIMARY KEY,
        section_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        question_order INTEGER NOT NULL,
        points REAL NOT NULL DEFAULT 1,

        FOREIGN KEY (section_id)
            REFERENCES test_sections(id) ON DELETE CASCADE,

        FOREIGN KEY (question_id)
            REFERENCES questions(id),

        UNIQUE (section_id, question_order),
        UNIQUE (id, question_id)
      );
    """);

    await db.execute("""
      INSERT INTO test_questions (id, section_id, question_id, question_order, points) VALUES
      (1, 1, 1, 1, 5.0),
      (2, 2, 4, 1, 5.0),
      (3, 3, 2, 1, 5.0),
      (4, 3, 3, 2, 5.0);
    """);

    // 5. Lượt làm bài & chấm điểm (test_attempts, attempt_answers, attempt_selected_options)
    await db.execute("""
      CREATE TABLE test_attempts (
        id INTEGER PRIMARY KEY,
        user_id INTEGER NOT NULL,
        test_id INTEGER NOT NULL,
        attempt_number INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL DEFAULT 'in_progress'
            CHECK (status IN ('in_progress', 'submitted', 'graded', 'expired')),
        started_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        submitted_at TEXT,
        total_score REAL,
        max_score REAL,
        time_spent_seconds INTEGER,

        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE,

        UNIQUE (user_id, test_id, attempt_number)
      );
    """);

    await db.execute("""
      INSERT INTO test_attempts (id, user_id, test_id, attempt_number, status, submitted_at, total_score, max_score, time_spent_seconds) VALUES
      (1, 3, 1, 1, 'graded', '2026-11-27 09:30:00', 10.0, 10.0, 1200);
    """);

    await db.execute("""
      CREATE TABLE attempt_answers (
        id INTEGER PRIMARY KEY,
        attempt_id INTEGER NOT NULL,
        test_question_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        answer_text TEXT,
        is_correct INTEGER
            CHECK (is_correct IS NULL OR is_correct IN (0, 1)),
        score_awarded REAL NOT NULL DEFAULT 0,
        answered_at TEXT DEFAULT CURRENT_TIMESTAMP,

        FOREIGN KEY (attempt_id)
            REFERENCES test_attempts(id) ON DELETE CASCADE,

        FOREIGN KEY (test_question_id, question_id)
            REFERENCES test_questions(id, question_id) ON DELETE CASCADE,

        UNIQUE (attempt_id, test_question_id),
        UNIQUE (id, question_id)
      );
    """);

    await db.execute("""
      INSERT INTO attempt_answers (id, attempt_id, test_question_id, question_id, answer_text, is_correct, score_awarded) VALUES
      (1, 1, 1, 1, NULL, 1, 5.0),
      (2, 1, 2, 4, '5', 1, 5.0);
    """);

    await db.execute("""
      CREATE TABLE attempt_selected_options (
        attempt_answer_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        option_id INTEGER NOT NULL,

        PRIMARY KEY (attempt_answer_id, option_id),

        FOREIGN KEY (attempt_answer_id, question_id)
            REFERENCES attempt_answers(id, question_id) ON DELETE CASCADE,

        FOREIGN KEY (question_id, option_id)
            REFERENCES question_options(question_id, id) ON DELETE CASCADE
      );
    """);

    await db.execute("""
      INSERT INTO attempt_selected_options (attempt_answer_id, question_id, option_id) VALUES
      (1, 1, 1);
    """);

    // 6. Đánh dấu câu hỏi & tiến độ học tập (bookmarks, user_topic_progress)
    await db.execute("""
      CREATE TABLE bookmarks (
        user_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,

        PRIMARY KEY (user_id, question_id),

        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
      );
    """);

    await db.execute("""
      INSERT INTO bookmarks (user_id, question_id) VALUES
      (3, 2);
    """);

    await db.execute("""
      CREATE TABLE user_topic_progress (
        user_id INTEGER NOT NULL,
        topic_id INTEGER NOT NULL,
        total_answered INTEGER NOT NULL DEFAULT 0,
        correct_answered INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT DEFAULT CURRENT_TIMESTAMP,

        PRIMARY KEY (user_id, topic_id),

        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE CASCADE,

        CHECK (total_answered >= 0),
        CHECK (correct_answered >= 0),
        CHECK (correct_answered <= total_answered)
      );
    """);

    await db.execute("""
      INSERT INTO user_topic_progress (user_id, topic_id, total_answered, correct_answered) VALUES
      (3, 2, 2, 2);
    """);
    await db.execute("""
      CREATE TABLE roles (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          description TEXT
      );
    """);
    await db.execute("""INSERT INTO roles (name, description) VALUES
                  ('student', 'Student account'),
                  ('teacher', 'Teacher account'),
                  ('admin', 'Administrator account');""");
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), "examBank.db");
    return await openDatabase(
      path,
      version: 1,
      onConfigure: (Database db) async {
        await db.execute("PRAGMA foreign_keys = ON;");
      },
      onCreate: (Database db, version) async => await _createDb(db),
    );
  }

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }
}
