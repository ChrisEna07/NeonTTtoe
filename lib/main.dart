import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/tic_tac_toe_game.dart';
import 'game/overlays/game_hud_overlay.dart';
import 'game/overlays/game_over_overlay.dart';
import 'game/overlays/main_menu_overlay.dart';

void main() {
  // Asegura que las vinculaciones de widgets estén listas antes de configurar la pantalla.
  WidgetsFlutterBinding.ensureInitialized();

  // Permitir todas las orientaciones.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const TicTacToeApp());
}

/// Widget raíz de la aplicación que configura el tema global de Flutter.
class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Neon Tic Tac Toe',
      debugShowCheckedModeBanner: false,
      // Definimos un tema oscuro premium para toda la aplicación.
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1), // Indigo
          brightness: Brightness.dark,
        ),
        fontFamily: 'Roboto', // Fuente limpia y moderna por defecto en Flutter.
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

/// Pantalla contenedora que alberga el lienzo del motor Flame y mapea los Overlays.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Instanciamos la clase principal de nuestro juego Flame.
  late final TicTacToeGame _game;

  @override
  void initState() {
    super.initState();
    _game = TicTacToeGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<TicTacToeGame>(
        game: _game,
        // Mapeo de identificadores de strings a constructores de Widgets tradicionales de Flutter.
        overlayBuilderMap: {
          'MainMenu': (BuildContext context, TicTacToeGame game) {
            return MainMenuOverlay(game: game);
          },
          'GameHUD': (BuildContext context, TicTacToeGame game) {
            return GameHUDOverlay(game: game);
          },
          'GameOver': (BuildContext context, TicTacToeGame game) {
            return GameOverOverlay(game: game);
          },
        },
        // Iniciamos la ejecución del juego abriendo el menú principal.
        initialActiveOverlays: const ['MainMenu'],
      ),
    );
  }
}
