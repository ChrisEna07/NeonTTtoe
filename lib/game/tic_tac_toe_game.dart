import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'ai/minimax_ai.dart';
import 'components/board_component.dart';
import 'components/winning_line.dart';

/// Enums para los modos de juego.
enum GameMode { local2Players, vsAI }

/// Enums para la dificultad de la IA.
enum Difficulty { easy, hard }

/// Estados posibles de una celda del tablero.
enum CellState { empty, x, o }

/// Estado general del juego.
enum GameStatus { menu, playing, gameOver }

/// Clase principal del juego que hereda de [FlameGame] e implementa notificaciones reactivas.
/// En Flame 1.6.0+, no se requiere un mixin en FlameGame para despachar eventos táctiles a los hijos.
class TicTacToeGame extends FlameGame with ChangeNotifier {
  // Configuración y Estado del Juego
  GameMode gameMode = GameMode.vsAI;
  Difficulty difficulty = Difficulty.hard;
  GameStatus gameStatus = GameStatus.menu;

  // Turno actual: por regla general inicia X.
  CellState currentTurn = CellState.x;

  // Tablero lógico representado por una matriz de 3x3.
  List<List<CellState>> boardState = List.generate(
    3,
    (_) => List.filled(3, CellState.empty),
  );

  // Contadores de puntuación acumulada.
  int scoreX = 0;
  int scoreO = 0;
  int scoreTies = 0;

  // Componente del tablero de juego.
  late BoardComponent boardComponent;

  // Bandera para bloquear interactividad del usuario mientras la IA calcula su turno.
  bool isAiThinking = false;

  // Instancia del controlador de IA.
  final MinimaxAI _ai = MinimaxAI();

  // Guardar la combinación ganadora para dibujar la línea animada.
  List<Point<int>>? winningCombo;

  @override
  Color backgroundColor() => const Color(0xFF0F172A); // Color de fondo neón oscuro elegante (slate-900)

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Validamos si no estamos bajo un entorno de test de widget.
    // El binding de test suele ser 'AutomatedTestWidgetsFlutterBinding', por lo que buscamos si contiene 'Test'.
    final bool isTesting = WidgetsBinding.instance.runtimeType.toString().contains('Test');

    if (!isTesting) {
      // Pre-cargar los sonidos de audio sintéticos para evitar retardo (latencia) la primera vez.
      await FlameAudio.audioCache.loadAll([
        'tap.wav',
        'error.wav',
        'win.wav',
        'draw.wav',
      ]);
    }

    // El juego se inicia mostrando únicamente el overlay del menú principal.
    overlays.add('MainMenu');
  }

  /// Método de asistencia para reproducir sonidos de forma segura (sin fallar en entornos de pruebas de widgets).
  void _playAudio(String fileName) {
    final bool isTesting = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTesting) {
      FlameAudio.play(fileName);
    }
  }

  /// Inicializa una nueva partida con la configuración seleccionada.
  void startGame(GameMode mode, Difficulty diff) {
    gameMode = mode;
    difficulty = diff;
    gameStatus = GameStatus.playing;
    currentTurn = CellState.x;
    winningCombo = null;
    isAiThinking = false;

    // Limpiar el estado lógico del tablero
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        boardState[i][j] = CellState.empty;
      }
    }

    // Remover componentes viejos del juego si los hay.
    children.whereType<BoardComponent>().forEach((b) => b.removeFromParent());
    children.whereType<WinningLineComponent>().forEach((w) => w.removeFromParent());

    // Crear y añadir el nuevo componente de tablero de forma responsiva.
    boardComponent = BoardComponent();
    add(boardComponent);

    // Ajustar los Overlays de la interfaz de usuario.
    overlays.remove('MainMenu');
    overlays.remove('GameOver');
    overlays.add('GameHUD');
    
    notifyListeners();
  }

  /// Procesa la jugada en una celda seleccionada (fila, columna).
  /// Retorna true si la jugada fue válida y se ejecutó con éxito.
  bool makeMove(int row, int col) {
    // Si el juego no está activo, ya terminó, o es turno de la IA, ignoramos el toque.
    if (gameStatus != GameStatus.playing || isAiThinking) return false;
    if (boardState[row][col] != CellState.empty) {
      // Si la celda ya está ocupada, aplicamos una sacudida (shake) a la celda y sonido de error.
      boardComponent.shakeCell(row, col);
      _playAudio('error.wav');
      return false;
    }

    // Aplicar la jugada en el estado lógico del tablero.
    boardState[row][col] = currentTurn;

    // Pintar el símbolo correspondiente en la celda visual.
    boardComponent.spawnSymbolAt(row, col, currentTurn);
    
    // Reproducir el sonido de jugada válida.
    _playAudio('tap.wav');

    // Comprobar si esta jugada finaliza el juego (victoria o empate).
    if (_checkWin(currentTurn)) {
      _handleWin(currentTurn);
      return true;
    }

    if (_checkTie()) {
      _handleTie();
      return true;
    }

    // Alternar turnos.
    _switchTurn();
    return true;
  }

  /// Alterna el turno del jugador y acciona la IA si el modo de juego es Singleplayer.
  void _switchTurn() {
    currentTurn = (currentTurn == CellState.x) ? CellState.o : CellState.x;

    // Notificar a los listeners/overlays para refrescar el turno actual en el HUD.
    notifyListeners();

    // Si el modo de juego es vs IA y ahora es el turno de la IA (representada por 'O').
    if (gameMode == GameMode.vsAI && currentTurn == CellState.o) {
      _triggerAiMove();
    }
  }

  /// Activa el proceso de pensamiento y ejecución de la jugada de la IA.
  Future<void> _triggerAiMove() async {
    isAiThinking = true;
    notifyListeners();
    
    // Agregamos un ligero retraso artificial de 600ms para que no sea instantáneo
    // y el jugador sienta que la IA está "pensando", mejorando el Game Juice.
    await Future.delayed(const Duration(milliseconds: 600));

    if (gameStatus != GameStatus.playing) {
      isAiThinking = false;
      notifyListeners();
      return;
    }

    Point<int> bestMove;
    if (difficulty == Difficulty.easy) {
      bestMove = _ai.getRandomMove(boardState);
    } else {
      bestMove = _ai.getBestMove(boardState);
    }

    // Ejecutar movimiento en el tablero lógico.
    int row = bestMove.x;
    int col = bestMove.y;
    boardState[row][col] = CellState.o;

    // Dibujar el símbolo de la IA en la celda correspondiente.
    boardComponent.spawnSymbolAt(row, col, CellState.o);
    
    // Sonido de tap de la IA.
    _playAudio('tap.wav');

    isAiThinking = false;

    // Validar resultados tras el movimiento de la IA.
    if (_checkWin(CellState.o)) {
      _handleWin(CellState.o);
      return;
    }

    if (_checkTie()) {
      _handleTie();
      return;
    }

    // Volver el turno al jugador X.
    currentTurn = CellState.x;
    notifyListeners();
  }

  /// Comprueba si el jugador dado tiene 3 en línea en el tablero actual.
  bool _checkWin(CellState player) {
    // Comprobar filas
    for (int i = 0; i < 3; i++) {
      if (boardState[i][0] == player &&
          boardState[i][1] == player &&
          boardState[i][2] == player) {
        winningCombo = [Point(i, 0), Point(i, 1), Point(i, 2)];
        return true;
      }
    }

    // Comprobar columnas
    for (int j = 0; j < 3; j++) {
      if (boardState[0][j] == player &&
          boardState[1][j] == player &&
          boardState[2][j] == player) {
        winningCombo = [Point(0, j), Point(1, j), Point(2, j)];
        return true;
      }
    }

    // Diagonal principal
    if (boardState[0][0] == player &&
        boardState[1][1] == player &&
        boardState[2][2] == player) {
      winningCombo = [Point(0, 0), Point(1, 1), Point(2, 2)];
      return true;
    }

    // Diagonal secundaria
    if (boardState[0][2] == player &&
        boardState[1][1] == player &&
        boardState[2][0] == player) {
      winningCombo = [Point(0, 2), Point(1, 1), Point(2, 0)];
      return true;
    }

    return false;
  }

  /// Comprueba si el tablero está lleno sin ningún ganador (Empate).
  bool _checkTie() {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (boardState[i][j] == CellState.empty) {
          return false;
        }
      }
    }
    return true;
  }

  /// Maneja las acciones posteriores al detectarse un ganador.
  void _handleWin(CellState winner) {
    gameStatus = GameStatus.gameOver;

    if (winner == CellState.x) {
      scoreX++;
    } else {
      scoreO++;
    }

    // 1. Dibujar línea ganadora animada si se detectó el combo.
    if (winningCombo != null) {
      final winningLine = WinningLineComponent(
        startCell: winningCombo!.first,
        endCell: winningCombo!.last,
      );
      add(winningLine);
    }

    // 2. Ejecutar efectos de partículas (confeti de victoria masivo y chispas).
    boardComponent.triggerWinParticles(winningCombo);
    
    // 3. Sonido de victoria.
    _playAudio('win.wav');

    // 4. Notificar overlays.
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (gameStatus == GameStatus.gameOver) {
        overlays.add('GameOver');
        notifyListeners();
      }
    });
  }

  /// Maneja las acciones posteriores al detectarse un empate.
  void _handleTie() {
    gameStatus = GameStatus.gameOver;
    scoreTies++;

    // Pequeño efecto visual de vibración general en el tablero para denotar el bloqueo/empate.
    boardComponent.shakeBoard();
    
    // Sonido de empate.
    _playAudio('draw.wav');

    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (gameStatus == GameStatus.gameOver) {
        overlays.add('GameOver');
        notifyListeners();
      }
    });
  }

  /// Reinicia la puntuación acumulada de la sesión actual.
  void resetScores() {
    scoreX = 0;
    scoreO = 0;
    scoreTies = 0;
    notifyListeners();
  }

  /// Regresa al menú inicial, quitando el tablero actual del motor.
  void returnToMenu() {
    gameStatus = GameStatus.menu;
    children.whereType<BoardComponent>().forEach((b) => b.removeFromParent());
    children.whereType<WinningLineComponent>().forEach((w) => w.removeFromParent());

    overlays.remove('GameHUD');
    overlays.remove('GameOver');
    overlays.add('MainMenu');
    notifyListeners();
  }
}
