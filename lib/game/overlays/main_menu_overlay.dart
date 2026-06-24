import 'dart:ui';
import 'package:flutter/material.dart';
import '../tic_tac_toe_game.dart';

/// Pantalla del menú principal con estética "Glassmorphism" y temática neón.
class MainMenuOverlay extends StatefulWidget {
  final TicTacToeGame game;

  const MainMenuOverlay({super.key, required this.game});

  @override
  State<MainMenuOverlay> createState() => _MainMenuOverlayState();
}

class _MainMenuOverlayState extends State<MainMenuOverlay> {
  GameMode _selectedMode = GameMode.vsAI;
  Difficulty _selectedDifficulty = Difficulty.hard;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              width: 380,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B).withValues(alpha: 0.65), // Slate oscuro translúcido moderno
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.25), // Borde morado neón sutil
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Título principal con estilo neón y gradiente
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFF22D3EE), Color(0xFF818CF8), Color(0xFFF43F5E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(bounds),
                    child: const Text(
                      'NEON TIC TAC TOE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Flame Engine FCS Edition',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF94A3B8),
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Sección: Selección de Modo de Juego
                  _buildSectionTitle('MODO DE JUEGO'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSelectorButton(
                          title: 'Contra IA',
                          subtitle: 'VS Máquina',
                          icon: Icons.android_rounded,
                          isSelected: _selectedMode == GameMode.vsAI,
                          activeColor: const Color(0xFF22D3EE),
                          onTap: () {
                            setState(() {
                              _selectedMode = GameMode.vsAI;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSelectorButton(
                          title: '1 vs 1',
                          subtitle: 'Local',
                          icon: Icons.people_alt_rounded,
                          isSelected: _selectedMode == GameMode.local2Players,
                          activeColor: const Color(0xFFF43F5E),
                          onTap: () {
                            setState(() {
                              _selectedMode = GameMode.local2Players;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Sección: Selección de Dificultad (solo si es vs IA)
                  if (_selectedMode == GameMode.vsAI) ...[
                    _buildSectionTitle('DIFICULTAD DE LA IA'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDifficultyButton(
                            title: 'FÁCIL',
                            isSelected: _selectedDifficulty == Difficulty.easy,
                            activeColor: const Color(0xFF34D399),
                            onTap: () {
                              setState(() {
                                _selectedDifficulty = Difficulty.easy;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDifficultyButton(
                            title: 'IMPOSIBLE',
                            isSelected: _selectedDifficulty == Difficulty.hard,
                            activeColor: const Color(0xFFA855F7),
                            onTap: () {
                              setState(() {
                                _selectedDifficulty = Difficulty.hard;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 36),
                  ] else ...[
                    const SizedBox(height: 12),
                  ],

                  // Botón para Iniciar el Juego
                  Container(
                    width: double.infinity,
                    height: 58,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        widget.game.startGame(_selectedMode, _selectedDifficulty);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'JUGAR AHORA',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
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

  /// Título de cada sección de opciones.
  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF64748B),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  /// Botón selector de Modo de Juego.
  Widget _buildSelectorButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : const Color(0xFF0F172A).withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFF334155),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? activeColor : const Color(0xFF64748B),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isSelected
                    ? activeColor.withValues(alpha: 0.8)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botón selector de Dificultad.
  Widget _buildDifficultyButton({
    required String title,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : const Color(0xFF0F172A).withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFF334155),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: isSelected ? Colors.white : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}
