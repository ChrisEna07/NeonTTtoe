import 'dart:ui';
import 'package:flutter/material.dart';
import '../tic_tac_toe_game.dart';

/// HUD de la partida que muestra el turno activo, el marcador y controles rápidos de forma reactiva.
class GameHUDOverlay extends StatelessWidget {
  final TicTacToeGame game;

  const GameHUDOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    // Usamos ListenableBuilder para escuchar los cambios en el estado del juego (ChangeNotifier)
    // y redibujar el HUD reactivamente ante cambios de turno, marcador o estado de la IA.
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        final bool isXTurn = game.currentTurn == CellState.x;
        final Color activeColor = isXTurn ? const Color(0xFF22D3EE) : const Color(0xFFF43F5E);
        
        final String turnText = game.isAiThinking
            ? 'IA PENSANDO...'
            : (isXTurn ? 'TURNO: X' : 'TURNO: O');

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // BARRA SUPERIOR: Controles y Marcador
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Botón Volver al Menú
                    _buildIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onPressed: () => game.returnToMenu(),
                      tooltip: 'Volver al Menú',
                    ),

                    // Marcador Central Glassmorphic
                    _buildScoreboard(),

                    // Botón Reiniciar Tablero
                    _buildIconButton(
                      icon: Icons.replay_rounded,
                      onPressed: () => game.startGame(game.gameMode, game.difficulty),
                      tooltip: 'Reiniciar Partida',
                    ),
                  ],
                ),

                // BARRA INFERIOR: Indicador de Turno Neón
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B).withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: activeColor.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: activeColor.withValues(alpha: 0.2),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Pequeña luz de estado pulsante
                          _buildPulseIndicator(activeColor),
                          const SizedBox(width: 10),
                          Text(
                            turnText,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                              color: activeColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Construye los botones superiores circulares y traslúcidos.
  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B).withValues(alpha: 0.5),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1.0,
            ),
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 20),
            tooltip: tooltip,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }

  /// Construye el marcador de puntuación acumulada.
  Widget _buildScoreboard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B).withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildScoreItem(
                label: 'JUGADOR (X)',
                score: game.scoreX,
                color: const Color(0xFF22D3EE),
              ),
              _buildDivider(),
              _buildScoreItem(
                label: 'EMPATES',
                score: game.scoreTies,
                color: const Color(0xFF94A3B8),
              ),
              _buildDivider(),
              _buildScoreItem(
                label: game.gameMode == GameMode.vsAI ? 'IA (O)' : 'JUGADOR (O)',
                score: game.scoreO,
                color: const Color(0xFFF43F5E),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Elemento individual del marcador.
  Widget _buildScoreItem({
    required String label,
    required int score,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: color.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$score',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  /// Separador vertical en el marcador.
  Widget _buildDivider() {
    return Container(
      height: 24,
      width: 1.0,
      color: Colors.white.withValues(alpha: 0.15),
      margin: const EdgeInsets.symmetric(horizontal: 14),
    );
  }

  /// Punto LED indicador de turno activo.
  Widget _buildPulseIndicator(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}
