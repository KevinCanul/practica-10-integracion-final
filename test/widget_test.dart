import 'package:flutter_test/flutter_test.dart';
import 'package:practica_10_integracion_final/main.dart';

void main() {
  testWidgets('Muestra la pantalla principal', (tester) async {
    await tester.pumpWidget(const ReporteApp());

    expect(find.text('Reporte Móvil'), findsOneWidget);
    expect(find.text('¡Bienvenido!'), findsOneWidget);
    expect(find.text('Resumen de actividad'), findsOneWidget);
  });
}
