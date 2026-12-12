import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:siworkout_mobile/app.dart';
import 'package:siworkout_mobile/core/session/session_manager.dart';
import 'package:siworkout_mobile/core/storage/token_storage.dart';

import 'support/fake_secure_key_value_store.dart';

void main() {
  setUp(() {
    Get.testMode = true;
  });

  tearDown(Get.reset);

  testWidgets('pengguna terautentikasi melihat app shell', (tester) async {
    final store = FakeSecureKeyValueStore(
      initialValues: <String, String>{TokenStorage.tokenKey: 'token-abc'},
    );
    final session = SessionManager(TokenStorage(store));
    await session.restore();

    await tester.pumpWidget(SiWorkoutApp(session: session));
    await tester.pumpAndSettle();

    expect(find.textContaining('Fondasi aplikasi siap'), findsOneWidget);
    expect(
      find.text('You have pushed the button this many times:'),
      findsNothing,
    );
  });

  testWidgets('pengguna tanpa token diarahkan ke halaman masuk', (
    tester,
  ) async {
    final session = SessionManager(TokenStorage(FakeSecureKeyValueStore()));
    await session.restore();

    await tester.pumpWidget(SiWorkoutApp(session: session));
    await tester.pumpAndSettle();

    expect(
      find.text('Halaman masuk akan diimplementasikan pada Sprint 6.'),
      findsOneWidget,
    );
    expect(find.textContaining('Fondasi aplikasi siap'), findsNothing);
  });
}
