# Neon Tic Tac Toe 🎮✨

¡Bienvenido a **Neon Tic Tac Toe**! Una reinvención moderna, premium y de alta calidad estética del clásico juego "Tres en Línea" (Tic Tac Toe), desarrollada para **Flutter** utilizando el motor de juegos **Flame** (bajo el sistema Flame Component System - FCS) e interfaces integradas de Flutter con efecto "Glassmorphism".

El juego cuenta con un diseño de luces de neón brillante, efectos visuales avanzados, sonido sintetizado estilo retro y una inteligencia artificial imbatible basada en el algoritmo **Minimax**.

---

## 📸 Vista de Funcionalidad y Uso

A continuación se presenta una galería con capturas de pantalla reales que muestran las diferentes vistas y la jugabilidad del juego:

<table align="center">
  <tr>
    <td align="center" width="50%">
      <b>Menú de Inicio (Glassmorphic)</b><br>
      Selección de modo (vs IA o 1v1) y dificultad.<br><br>
      <img src="assets/screenshots/1721c9b6-a3c1-43ce-9ff8-5a2229617491.jpg" width="85%" alt="Menú de Inicio"/>
    </td>
    <td align="center" width="50%">
      <b> HUD & Tablero de Juego</b><br>
      Indicadores LED de turno activo y marcador en tiempo real.<br><br>
      <img src="assets/screenshots/430421f5-8e1c-4087-99f8-c548653dd331.jpg" width="85%" alt="HUD de Juego"/>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <b>Línea Ganadora y Confeti</b><br>
      Efectos de trazo de victoria y confeti de partículas.<br><br>
      <img src="assets/screenshots/a7fe078b-297f-4bff-9dae-a6a1fe61a8e3.jpg" width="85%" alt="Victoria Confeti"/>
    </td>
    <td align="center" width="50%">
      <b>Gameplay Responsivo</b><br>
      Centrado geométrico de fichas y trazo de neón cyan/rosa.<br><br>
      <img src="assets/screenshots/c9672dea-b250-4475-a605-5b040206d55d.jpg" width="85%" alt="Gameplay"/>
    </td>
  </tr>
</table>

---

## 🚀 Características Clave

*   **Arquitectura Modular Flame (FCS):** Diseñado con separación estricta de componentes (Tablero, Celdas, Símbolos X/O, Línea Ganadora) respetando los principios SOLID.
*   **Diseño Premium Estilo Neón:** Todos los elementos visuales del tablero y las fichas están dibujados en el `Canvas` de Flame usando capas de desenfoque de máscara para emular un brillo de luz de neón real.
*   **Efecto Glassmorphism en Overlays:** Uso de `BackdropFilter` de Flutter para crear menús y pantallas flotantes translúcidas y desenfocadas de alta gama.
*   **Inteligencia Artificial con Minimax:**
    *   *Modo Fácil:* Decisiones basadas en jugadas aleatorias.
    *   *Modo Imposible (Minimax):* Un algoritmo recursivo que analiza el árbol completo de decisiones del tablero. Juega de forma perfecta, haciendo que sea imposible ganarle (solo se le puede empatar o perder).
*   **Audio Arcade Sintetizado de 0ms:** Sonidos retro generados algorítmicamente mediante código en formato `.wav` (`tap`, `error`, `win`, `draw`) integrados con `flame_audio` para retroalimentación instantánea.
*   **Física de Partículas & Jugo del Juego (Game Juice):**
    *   Animación elástica pop-in (`ScaleEffect` con `Curves.easeOutBack`) al colocar fichas.
    *   Efecto de sacudida (*shake*) al realizar jugadas inválidas o empates.
    *   Lluvia masiva de confeti y chispas neón desde el borde superior de la pantalla en la victoria.

---

## 🛠️ Estructura del Código

La lógica del juego se organiza de la siguiente manera:

*   `lib/main.dart`: Inicializador de Flutter, definición de temas y enlace de Overlays.
*   `lib/game/tic_tac_toe_game.dart`: Controlador principal del estado del juego (turnos, puntuaciones y lógica global).
*   `lib/game/ai/minimax_ai.dart`: Algoritmo de Inteligencia Artificial Minimax.
*   `lib/game/components/`:
    *   `board_component.dart`: Dibujado del tablero de neón, partículas de victoria y confeti.
    *   `cell_component.dart`: Entrada táctil responsiva en cada cuadrante.
    *   `symbols.dart`: Definición del dibujado de la `X` (Cyan) y la `O` (Rosa/Rojo) con efectos de entrada.
    *   `winning_line.dart`: Animación de trazado progresivo en la línea de victoria.
*   `lib/game/overlays/`: Interfaces construidas con widgets de Flutter (`MainMenu`, `GameHUD`, `GameOver`).

---

## 📦 Configuración y Ejecución Local

### Prerrequisitos
Asegúrate de contar con el SDK de Flutter instalado (versión 3.22 o superior recomendada).

1.  **Clonar el repositorio:**
    ```bash
    git clone https://github.com/tu-usuario/neon-tictactoe.git
    cd neon-tictactoe
    ```

2.  **Obtener dependencias de Flutter:**
    ```bash
    flutter pub get
    ```

3.  **Ejecutar el proyecto en modo depuración/desarrollo:**
    ```bash
    flutter run
    ```
    *Nota: El juego es 100% responsivo y funciona perfectamente en Android, iOS, Windows, macOS, Linux y Web.*

4.  **Ejecutar pruebas unitarias de la interfaz:**
    ```bash
    flutter test
    ```

---

## 📱 Generación del APK Optimizado (Split per ABI)

Para compilar la versión definitiva de Android distribuyendo paquetes ligeros por arquitectura:

```bash
flutter build apk --split-per-abi
```

Los instaladores resultantes se ubicarán en `build/app/outputs/flutter-apk/`:
*   `app-arm64-v8a-release.apk` (Recomendado para la gran mayoría de móviles modernos).
*   `app-armeabi-v7a-release.apk` (Para móviles antiguos).
*   `app-x86_64-release.apk` (Para emuladores y tablets específicos).
