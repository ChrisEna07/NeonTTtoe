import 'package:flame/components.dart';
import 'package:flame/events.dart';
import '../tic_tac_toe_game.dart';

/// Componente interactivo que representa cada una de las 9 casillas del tablero.
class CellComponent extends PositionComponent with TapCallbacks, HasGameReference<TicTacToeGame> {
  final int row;
  final int col;

  CellComponent({required this.row, required this.col});

  @override
  Future<void> onLoad() async {
    super.onLoad();
    // La celda es transparente; su contenedor visual es delineado por el BoardComponent
    // y su contenido visual son los símbolos XSymbol u OSymbol agregados como hijos.
  }

  /// Evento que se dispara al detectar un toque sobre la celda.
  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    
    // Notifica al juego principal que esta coordenada de celda ha sido pulsada.
    game.makeMove(row, col);
  }
}
