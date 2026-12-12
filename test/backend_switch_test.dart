import 'package:flutter_test/flutter_test.dart';
import 'package:e_learning/core/Services/backend_config.dart';
import 'package:e_learning/core/helpers/helper_dio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the app reads from Firestore by default and keeps the old server', () {
    expect(Backend.useFirestore, isTrue);
    expect(Backend.legacyBaseUrl, contains('elbyazin.com'));
  });

  test('a failed read throws instead of pretending to succeed', () async {
    // No Firebase app in the test environment, so the Firestore read fails.
    // The old HelperDio returned a fake 200 with empty data here, which made
    // every screen look like it had no content and hid the failure.
    await expectLater(
      HelperDio.get(endpoint: 'courses'),
      throwsA(anything),
    );
  });

  test('an endpoint with no Firestore mapping fails loudly', () async {
    await expectLater(
      HelperDio.get(endpoint: 'not/a/real/endpoint'),
      throwsA(anything),
    );
  });
}
