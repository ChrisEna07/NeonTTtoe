// Basic widget smoke test for TicTacToeApp.

import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe/main.dart';

void main() {
  testWidgets('App menu title smoke test', (WidgetTester tester) async {
    // Construir la aplicación y disparar un frame.
    await tester.pumpWidget(const TicTacToeApp());
    
    // Avanzar el reloj un poco para permitir la inicialización asíncrona de Flame y overlays
    // sin caer en un bucle infinito (como pasaría con pumpAndSettle por el bucle de juego continuo).
    await tester.pump(const Duration(milliseconds: 500));

    // Verificar que el título del menú principal 'NEON TIC TAC TOE' esté presente.
    expect(find.text('NEON TIC TAC TOE'), findsOneWidget);
  });
}
