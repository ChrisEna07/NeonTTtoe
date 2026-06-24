import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import '../tic_tac_toe_game.dart';
import 'cell_component.dart';
import 'symbols.dart';

/// Componente que dibuja la cuadrícula del tablero y administra las 9 celdas y efectos visuales.
class BoardComponent extends PositionComponent with HasGameReference<TicTacToeGame> {
  // Matriz de referencias de componentes de celda
  final List<List<CellComponent>> cells = List.generate(
    3,
    (r) => List.generate(3, (c) => CellComponent(row: r, col: c)),
  );

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Añadir todos los componentes de las celdas como hijos de este tablero.
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        add(cells[r][c]);
      }
    }

    // Inicializar el tamaño y posición por primera vez.
    _recalculateLayout();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Recalcular tamaño y posición de manera responsiva cuando la ventana cambie de tamaño.
    _recalculateLayout();
  }

  /// Ajusta dinámicamente las dimensiones del tablero y las celdas para que sea responsivo.
  void _recalculateLayout() {
    final gameSize = game.size;
    // El tablero será un cuadrado cuyo lado mide el 80% de la dimensión menor disponible.
    final double boardSide = min(gameSize.x, gameSize.y) * 0.8;
    
    size = Vector2.all(boardSide);
    // Centramos el tablero en el lienzo de juego.
    position = (gameSize - size) / 2;

    // Ajustar el tamaño y la posición relativa de cada celda individual de forma proporcional.
    final double cellSize = boardSide / 3;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        cells[r][c].size = Vector2.all(cellSize);
        cells[r][c].position = Vector2(c * cellSize, r * cellSize);
      }
    }
  }

  /// Dibuja las líneas de la cuadrícula con un diseño moderno tipo neón.
  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final double w = size.x;
    final double h = size.y;
    final double stepX = w / 3;
    final double stepY = h / 3;

    // Pintura del brillo de fondo (glow) de las líneas.
    final glowPaint = Paint()
      ..color = const Color(0xFF6366F1).withValues(alpha: 0.3) // Color Indigo translúcido moderno
      ..strokeWidth = 12.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8); // Desenfoque neón

    // Pintura principal de la línea.
    final linePaint = Paint()
      ..color = const Color(0xFF818CF8) // Color Indigo neón brillante
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Dibujar las líneas verticales.
    for (int i = 1; i < 3; i++) {
      final double x = stepX * i;
      // Dibujar brillo neón.
      canvas.drawLine(Offset(x, 0), Offset(x, h), glowPaint);
      // Dibujar línea nítida superior.
      canvas.drawLine(Offset(x, 0), Offset(x, h), linePaint);
    }

    // Dibujar las líneas horizontales.
    for (int i = 1; i < 3; i++) {
      final double y = stepY * i;
      // Dibujar brillo neón.
      canvas.drawLine(Offset(0, y), Offset(w, y), glowPaint);
      // Dibujar línea nítida superior.
      canvas.drawLine(Offset(0, y), Offset(w, y), linePaint);
    }
  }

  /// Spawnea un componente visual (X o O) en una casilla determinada con efecto pop-in.
  void spawnSymbolAt(int row, int col, CellState state) {
    // Limpiamos cualquier símbolo existente en esa celda.
    cells[row][col].children.whereType<SymbolComponent>().forEach((s) => s.removeFromParent());

    if (state == CellState.empty) return;

    SymbolComponent symbol;
    if (state == CellState.x) {
      symbol = XSymbol();
    } else {
      symbol = OSymbol();
    }

    // El símbolo tendrá dimensiones proporcionales a la celda (70% del tamaño).
    final double symbolSize = cells[row][col].size.x * 0.7;
    symbol.size = Vector2.all(symbolSize);
    
    // Centrar el símbolo dentro del CellComponent.
    // Dado que el ancla del símbolo es Anchor.center, su posición debe coincidir con el centro de la celda.
    symbol.position = cells[row][col].size / 2;

    cells[row][col].add(symbol);
  }

  /// Genera una vibración visual rápida en una celda al intentar un movimiento no válido.
  void shakeCell(int row, int col) {
    final cell = cells[row][col];
    cell.add(
      SequenceEffect([
        MoveEffect.by(Vector2(-6, 0), EffectController(duration: 0.04, alternate: true)),
        MoveEffect.by(Vector2(6, 0), EffectController(duration: 0.04, alternate: true)),
        MoveEffect.by(Vector2(-3, 0), EffectController(duration: 0.04, alternate: true)),
        MoveEffect.by(Vector2(3, 0), EffectController(duration: 0.04, alternate: true)),
        MoveEffect.by(Vector2(0, 0), EffectController(duration: 0.02)),
      ]),
    );
  }

  /// Genera una vibración general en todo el tablero (utilizado para empates).
  void shakeBoard() {
    add(
      SequenceEffect([
        MoveEffect.by(Vector2(-12, 0), EffectController(duration: 0.05, alternate: true)),
        MoveEffect.by(Vector2(12, 0), EffectController(duration: 0.05, alternate: true)),
        MoveEffect.by(Vector2(-8, 8), EffectController(duration: 0.05, alternate: true)),
        MoveEffect.by(Vector2(8, -8), EffectController(duration: 0.05, alternate: true)),
        MoveEffect.by(Vector2(0, 0), EffectController(duration: 0.03)),
      ]),
    );
  }

  /// Dispara una explosión de partículas neón y una lluvia de confeti de victoria por toda la pantalla.
  void triggerWinParticles(List<Point<int>>? combo) {
    final random = Random();
    final List<Color> colors = [
      const Color(0xFF22D3EE), // Cyan neón
      const Color(0xFFF43F5E), // Rosa neón
      const Color(0xFFA855F7), // Morado neón
      const Color(0xFF34D399), // Verde neón
      const Color(0xFFFBBF24), // Amarillo neón
    ];

    // 1. Explosión de chispas en las celdas ganadoras (si hay combo).
    if (combo != null) {
      for (var point in combo) {
        final cell = cells[point.x][point.y];
        final Vector2 cellCenter = cell.position + (cell.size / 2);

        final sparkleComponent = ParticleSystemComponent(
          particle: Particle.generate(
            count: 30,
            lifespan: 1.2,
            generator: (i) {
              final angle = random.nextDouble() * 2 * pi;
              final speed = 40.0 + random.nextDouble() * 120.0;
              final velocity = Vector2(cos(angle) * speed, sin(angle) * speed);
              final color = colors[random.nextInt(colors.length)];

              return AcceleratedParticle(
                position: cellCenter.clone(),
                speed: velocity,
                acceleration: Vector2(0, 100),
                child: CircleParticle(
                  radius: 2.0 + random.nextDouble() * 3.0,
                  paint: Paint()
                    ..color = color
                    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
                ),
              );
            },
          ),
        );
        add(sparkleComponent);
      }
    }

    // 2. Lluvia masiva de confeti de victoria cayendo desde la parte superior de la pantalla.
    final gameSize = game.size;
    final confettiComponent = ParticleSystemComponent(
      particle: Particle.generate(
        count: 100, // Cantidad abundante de confeti
        lifespan: 3.5, // Tiempo suficiente para que cruce la pantalla
        generator: (i) {
          // Posición X aleatoria a lo ancho de la pantalla.
          final xPos = random.nextDouble() * gameSize.x;
          // Ajustar la coordenada Y al tope superior absoluto del lienzo (-position.y relativo a este tablero).
          final initialPos = Vector2(xPos - position.x, -position.y - 20);
          
          // Velocidad inicial hacia abajo con un leve balanceo lateral.
          final velocity = Vector2(
            -30.0 + random.nextDouble() * 60.0,
            80.0 + random.nextDouble() * 140.0,
          );
          
          final color = colors[random.nextInt(colors.length)];

          return AcceleratedParticle(
            position: initialPos,
            speed: velocity,
            acceleration: Vector2(-10.0 + random.nextDouble() * 20.0, 150.0), // Aceleración por gravedad
            child: CircleParticle(
              radius: 4.0 + random.nextDouble() * 6.0, // Confeti de mayor tamaño
              paint: Paint()
                ..color = color
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
            ),
          );
        },
      ),
    );
    add(confettiComponent);
  }
}
