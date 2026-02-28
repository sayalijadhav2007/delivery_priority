import 'package:dual_role_delivery_app/core/theme/dual_role_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App loads login screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: DualRoleApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Secure Login'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
