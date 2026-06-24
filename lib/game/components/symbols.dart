import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

/// Clase base para los símbolos visuales del tablero (X y O).
abstract class SymbolComponent extends PositionComponent {
  SymbolComponent() {
    // Establecemos el ancla al centro para que la escala y rotación se apliquen desde el medio del componente.
    anchor = Anchor.center;
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Iniciamos la escala en 0 (invisible).
    scale = Vector2.zero();

    // Efecto Pop-In: Escalado suave de 0.0 a 1.0 usando una curva elástica/rebote.
    add(
      ScaleEffect.to(
        Vector2.all(1.0),
        EffectController(
          duration: 0.35,
          curve: Curves.easeOutBack, // Curva de rebote para hacer que se sienta "vivo" (Game Juice)
        ),
      ),
    );
  }
}

/// Representa el símbolo 'X' con un estilo de luz neón cyan.
class XSymbol extends SymbolComponent {
  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;
    final double margin = w * 0.15; // Pequeño margen interno

    // Pintura para el brillo neón (glow)
    final glowPaint = Paint()
      ..color = const Color(0xFF06B6D4).withValues(alpha: 0.35) // Cyan neón translúcido
      ..strokeWidth = 14.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Pintura para el trazo principal brillante
    final linePaint = Paint()
      ..color = const Color(0xFF22D3EE) // Cyan neón nítido
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Diagonal 1: De arriba-izquierda a abajo-derecha
    canvas.drawLine(Offset(margin, margin), Offset(w - margin, h - margin), glowPaint);
    canvas.drawLine(Offset(margin, margin), Offset(w - margin, h - margin), linePaint);

    // Diagonal 2: De arriba-derecha a abajo-izquierda
    canvas.drawLine(Offset(w - margin, margin), Offset(margin, h - margin), glowPaint);
    canvas.drawLine(Offset(w - margin, margin), Offset(margin, h - margin), linePaint);
  }
}

/// Representa el símbolo 'O' con un estilo de luz neón rosa/magenta.
class OSymbol extends SymbolComponent {
  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;
    final double radius = (w * 0.7) / 2;
    final Offset center = Offset(w / 2, h / 2);

    // Pintura para el brillo neón (glow)
    final glowPaint = Paint()
      ..color = const Color(0xFFE11D48).withValues(alpha: 0.35) // Rosa neón translúcido
      ..strokeWidth = 14.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Pintura para el anillo principal brillante
    final circlePaint = Paint()
      ..color = const Color(0xFFF43F5E) // Rosa neón nítido
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;

    // Dibujar brillo neón
    canvas.drawCircle(center, radius, glowPaint);
    // Dibujar anillo nítido
    canvas.drawCircle(center, radius, circlePaint);
  }
}
