import 'package:flutter_test/flutter_test.dart';

import 'package:lezzet_duraklari_flutter/main.dart';

void main() {
  testWidgets('Lezzet Durakları mobil kabuğu yüklenir', (tester) async {
    await tester.pumpWidget(const LezzetDuraklariApp());
    await tester.pump();

    expect(find.text('Lezzeti Keşfet, Rotanı Kur'), findsOneWidget);
    expect(find.text('Lezzet Durakları Keşif Rehberi'), findsOneWidget);
    expect(find.text('Yakınındaki Lezzetler'), findsOneWidget);
  });
}
