import 'dart:math';
import '../tic_tac_toe_game.dart';

/// Clase que contiene la lógica de Inteligencia Artificial para el juego.
class MinimaxAI {
  final Random _random = Random();

  /// Elige un movimiento aleatorio entre las celdas disponibles (Modo Fácil).
  Point<int> getRandomMove(List<List<CellState>> board) {
    List<Point<int>> emptyCells = [];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (board[r][c] == CellState.empty) {
          emptyCells.add(Point(r, c));
        }
      }
    }
    // Retorna uno al azar. Como siempre hay al menos una celda libre antes del turno de la IA, no estará vacío.
    return emptyCells[_random.nextInt(emptyCells.length)];
  }

  /// Calcula el mejor movimiento óptimo utilizando el algoritmo recursivo Minimax (Modo Difícil).
  Point<int> getBestMove(List<List<CellState>> board) {
    int bestScore = -999999;
    Point<int> bestMove = const Point(-1, -1);

    // Iteramos por todas las celdas del tablero.
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        // Si la celda está vacía, simulamos la jugada para la IA ('O').
        if (board[r][c] == CellState.empty) {
          board[r][c] = CellState.o;
          
          // Evaluamos esta jugada de forma recursiva con minimax.
          // Como la siguiente jugada es del humano ('X'), llamamos a minimax con isMaximizing = false.
          int score = _minimax(board, 0, false);
          
          // Deshacemos la jugada simulada.
          board[r][c] = CellState.empty;

          // Si el puntaje es mayor que el mejor encontrado hasta ahora, lo actualizamos.
          if (score > bestScore) {
            bestScore = score;
            bestMove = Point(r, c);
          }
        }
      }
    }

    return bestMove;
  }

  /// El algoritmo Minimax recursivo propiamente dicho.
  /// Evalúa el tablero simulando todas las jugadas y prediciendo las respuestas óptimas de ambos jugadores.
  /// 
  /// [depth] representa la profundidad de la recursión (número de jugadas a futuro).
  /// [isMaximizing] indica si el turno simulado pertenece al maximizador (IA, 'O') o al minimizador (Humano, 'X').
  int _minimax(List<List<CellState>> board, int depth, bool isMaximizing) {
    // 1. CASOS BASE (Evaluar si el estado actual es terminal).
    // Si gana la IA ('O'), retornamos una puntuación positiva. Restamos 'depth' para preferir victorias rápidas.
    if (_checkWinState(board, CellState.o)) {
      return 10 - depth;
    }
    // Si gana el humano ('X'), retornamos una puntuación negativa. Sumamos 'depth' para preferir alargar la partida.
    if (_checkWinState(board, CellState.x)) {
      return -10 + depth;
    }
    // Si no quedan movimientos vacíos, es un empate. Retornamos 0.
    if (_isBoardFull(board)) {
      return 0;
    }

    // 2. RECURSIÓN
    if (isMaximizing) {
      // Turno de la IA: Maximizar el puntaje.
      int bestScore = -999999;
      for (int r = 0; r < 3; r++) {
        for (int c = 0; c < 3; c++) {
          if (board[r][c] == CellState.empty) {
            board[r][c] = CellState.o; // Simula jugada de la IA.
            int score = _minimax(board, depth + 1, false);
            board[r][c] = CellState.empty; // Deshacer.
            bestScore = max(bestScore, score);
          }
        }
      }
      return bestScore;
    } else {
      // Turno del Humano: Minimizar el puntaje (asumiendo que el humano jugará de forma perfecta).
      int bestScore = 999999;
      for (int r = 0; r < 3; r++) {
        for (int c = 0; c < 3; c++) {
          if (board[r][c] == CellState.empty) {
            board[r][c] = CellState.x; // Simula jugada del Humano.
            int score = _minimax(board, depth + 1, true);
            board[r][c] = CellState.empty; // Deshacer.
            bestScore = min(bestScore, score);
          }
        }
      }
      return bestScore;
    }
  }

  /// Verifica si el jugador dado ha ganado en una configuración simulada del tablero.
  bool _checkWinState(List<List<CellState>> board, CellState player) {
    // Filas
    for (int i = 0; i < 3; i++) {
      if (board[i][0] == player && board[i][1] == player && board[i][2] == player) {
        return true;
      }
    }
    // Columnas
    for (int j = 0; j < 3; j++) {
      if (board[0][j] == player && board[1][j] == player && board[2][j] == player) {
        return true;
      }
    }
    // Diagonal principal
    if (board[0][0] == player && board[1][1] == player && board[2][2] == player) {
      return true;
    }
    // Diagonal secundaria
    if (board[0][2] == player && board[1][1] == player && board[2][0] == player) {
      return true;
    }
    return false;
  }

  /// Verifica si el tablero ya no posee celdas vacías.
  bool _isBoardFull(List<List<CellState>> board) {
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (board[r][c] == CellState.empty) {
          return false;
        }
      }
    }
    return true;
  }
}
