import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:e_learning/core/shared_pref.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reading a preference before init returns null instead of crashing', () {
    expect(SharedPrefHelper.isInitialized, isFalse);
    expect(SharedPrefHelper.getPref('token'), isNull);
    expect(SharedPrefHelper.getPref('id'), isNull);
  });

  test('writing before init fails quietly instead of crashing', () async {
    expect(await SharedPrefHelper.setStringPref('email', 'a@b.c'), isFalse);
  });

  test('reads and writes once init has run', () async {
    SharedPreferences.setMockInitialValues({'token': 'abc', 'id': '42'});
    await SharedPrefHelper.init();
    expect(SharedPrefHelper.isInitialized, isTrue);
    expect(SharedPrefHelper.getPref('token'), 'abc');
    expect(SharedPrefHelper.getPref('id'), '42');
    expect(await SharedPrefHelper.setStringPref('email', 'nehad@example.com'), isTrue);
    expect(SharedPrefHelper.getPref('email'), 'nehad@example.com');
    expect(await SharedPrefHelper.removePref('email'), isTrue);
    expect(SharedPrefHelper.getPref('email'), isNull);
  });
}
