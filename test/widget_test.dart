import 'package:app_crud/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('muestra la pantalla inicial de MediaExplorer', (tester) async {
    await tester.pumpWidget(const MediaExplorerApp());

    expect(find.text('MediaExplorer App'), findsOneWidget);
    expect(find.text('Mi coleccion'), findsOneWidget);
    expect(find.text('Explorar API externa'), findsOneWidget);
  });
}
