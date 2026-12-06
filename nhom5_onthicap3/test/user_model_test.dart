import 'package:flutter_test/flutter_test.dart';
import 'package:nhom5_onthicap3/helpers/helper.dart';
import 'package:nhom5_onthicap3/models/user.dart';

void main() {
  test('randomString đúng độ dài', () {
    expect(Helper.randomString(32).length, 32);
  });

  test('User toMap/fromMap', () {
    const u = User(
      id: 1,
      fullName: 'Le Hoang Nam',
      email: 'nam@x.vn',
      passwordHash: 'h',
    );
    final back = User.fromMap(u.toMap());
    expect(back.id, 1);
    expect(back.role, 'student');
    expect(back.fullName, 'Le Hoang Nam');
  });
}
