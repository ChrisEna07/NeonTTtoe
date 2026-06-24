import 'dart:ui';
import 'package:flutter/material.dart';
import '../tic_tac_toe_game.dart';

/// Modal flotante de fin de juego con efecto translúcido y resultados del marcador.
class GameOverOverlay extends StatelessWidget {
  final TicTacToeGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    // 1. Determinar el resultado de la partida actual
    String titleText = '';
    Color resultColor = Colors.white;
    IconData resultIcon = Icons.emoji_events_rounded;

    final bool isVsAi = game.gameMode == GameMode.vsAI;
    final List<List<CellState>> board = game.boardState;

    // Verificar si ganó X
    if (_checkPlayerWin(board, CellState.x)) {
      titleText = isVsAi ? '¡HAS GANADO!' : '¡VICTORIA PARA X!';
      resultColor = const Color(0xFF22D3EE); // Cyan neón
      resultIcon = Icons.emoji_events_rounded;
    }
    // Verificar si ganó O
    else if (_checkPlayerWin(board, CellState.o)) {
      titleText = isVsAi ? '¡TE HA VENCIDO LA IA!' : '¡VICTORIA PARA O!';
      resultColor = const Color(0xFFF43F5E); // Rosa neón
      resultIcon = isVsAi ? Icons.smart_toy_rounded : Icons.emoji_events_rounded;
    }
    // Si no ganó ninguno, entonces es empate
    else {
      titleText = '¡EMPATE!';
      resultColor = const Color(0xFF94A3B8); // Gris slate
      resultIcon = Icons.balance_rounded;
    }

    return Container(
      color: Colors.black.withValues(alpha: 0.4), // Capa de sombra de fondo para oscurecer la pantalla
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              width: 340,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withValues(alpha: 0.8), // Slate translúcido
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: resultColor.withValues(alpha: 0.35),
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: resultColor.withValues(alpha: 0.15),
                    blurRadius: 35,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icono temático del resultado
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: resultColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      resultIcon,
                      size: 56,
                      color: resultColor,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Título del resultado
                  Text(
                    titleText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: resultColor,
                      shadows: [
                        Shadow(
                          color: resultColor.withValues(alpha: 0.4),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  const Text(
                    'La partida ha finalizado. ¿Quieres revancha?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // BOTÓN: Jugar de nuevo
                  Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [resultColor, resultColor.withValues(alpha: 0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: resultColor.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        game.startGame(game.gameMode, game.difficulty);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'JUGAR DE NUEVO',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // BOTÓN: Menú Principal
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => game.returnToMenu(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF475569),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'MENÚ PRINCIPAL',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Método auxiliar local para determinar si el jugador dado ganó.
  bool _checkPlayerWin(List<List<CellState>> board, CellState player) {
    for (int i = 0; i < 3; i++) {
      if (board[i][0] == player && board[i][1] == player && board[i][2] == player) return true;
      if (board[0][i] == player && board[1][i] == player && board[2][i] == player) return true;
    }
    if (board[0][0] == player && board[1][1] == player && board[2][2] == player) return true;
    if (board[0][2] == player && board[1][1] == player && board[2][0] == player) return true;
    return false;
  }
}
