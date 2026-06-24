import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../tic_tac_toe_game.dart';

/// Componente visual que dibuja una línea neón animada sobre el trío de celdas ganadoras.
class WinningLineComponent extends PositionComponent with HasGameReference<TicTacToeGame> {
  final Point<int> startCell;
  final Point<int> endCell;

  // Porcentaje de progreso de la animación de dibujado (de 0.0 a 1.0).
  double progress = 0.0;

  WinningLineComponent({
    required this.startCell,
    required this.endCell,
  });

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // Prioridad alta de dibujado para que aparezca por encima de los símbolos y el tablero.
    priority = 10;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    // Incrementar el progreso de la animación de crecimiento de la línea.
    if (progress < 1.0) {
      progress += dt * 2.0; // Se completa en 0.5 segundos (1.0 / 2.0).
      if (progress > 1.0) {
        progress = 1.0;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Obtener referencias al tablero y las celdas para calcular posiciones absolutas dinámicamente (responsivo).
    final board = game.boardComponent;
    
    final cellStart = board.cells[startCell.x][startCell.y];
    final cellEnd = board.cells[endCell.x][endCell.y];

    // Centro local del primer elemento respecto al tablero.
    final Vector2 startLocal = cellStart.position + (cellStart.size / 2);
    // Centro local del último elemento respecto al tablero.
    final Vector2 endLocal = cellEnd.position + (cellEnd.size / 2);

    // Convertir a coordenadas absolutas del lienzo del juego.
    final Vector2 startPos = board.position + startLocal;
    final Vector2 endPos = board.position + endLocal;

    // Calcular la posición final actual según el progreso de la animación.
    final Vector2 currentEndPos = startPos + (endPos - startPos) * progress;

    // Pintura del brillo de victoria (glow verde/esmeralda neón)
    final glowPaint = Paint()
      ..color = const Color(0xFF10B981).withValues(alpha: 0.4) // Verde esmeralda neón translúcido moderno
      ..strokeWidth = 16.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    // Pintura de la línea nítida frontal
    final linePaint = Paint()
      ..color = const Color(0xFF34D399) // Verde esmeralda brillante
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Dibujar línea de brillo neón
    canvas.drawLine(
      Offset(startPos.x, startPos.y),
      Offset(currentEndPos.x, currentEndPos.y),
      glowPaint,
    );

    // Dibujar línea principal
    canvas.drawLine(
      Offset(startPos.x, startPos.y),
      Offset(currentEndPos.x, currentEndPos.y),
      linePaint,
    );
  }
}
