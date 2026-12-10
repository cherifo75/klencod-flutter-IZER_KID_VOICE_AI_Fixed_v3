import 'package:flutter_test/flutter_test.dart';
import 'package:izer_kid_voice_ai/main.dart';

void main() {
  testWidgets('app renders title and controls', (tester) async {
    await tester.pumpWidget(const IzerKidVoiceApp());
    expect(find.text('IZER KID VOICE AI'), findsOneWidget);
    expect(find.text('بدء تغيير الصوت'), findsOneWidget);
    expect(find.text('مستوى رفع النبرة'), findsOneWidget);
  });
}
