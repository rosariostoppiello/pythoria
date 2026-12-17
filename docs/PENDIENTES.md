# Pendientes, decisiones y errores conocidos

## Decisiones tomadas (no estaban definidas)

- **Archivos movidos**: `DISENO.md` → `docs/`, `worlds.json` → `data/`, `PROMPT_CLAUDE_CODE.md` → `docs/` (estaban en la raíz).
- **Tema generado desde código**: `resources/ui_theme.tres` se genera con `godot --headless --path . -s tools/gen_theme.gd` a partir de `scripts/core/theme_colors.gd`. Así los colores viven en un solo lugar. Si cambiás la paleta, volvé a correr ese comando.
- **Fuentes**: se usan las versiones variables oficiales de Google Fonts (`Fredoka`, `FiraCode`, `Nunito`) con `FontVariation` para elegir el peso. Licencias OFL junto a cada fuente.
- **Acciones de entrada** (`move_*`, `interact`, `pause`) se registran en código en `SceneManager._setup_inputs()` en vez de en `project.godot`, para no depender del editor.
- **Interfaz armada en código**: las escenas `.tscn` tienen solo el nodo raíz con su script; la interfaz se construye en `_ready()` con los helpers de `scripts/ui/ui.gd` y el tema central. Es más fácil de mantener sin el editor y garantiza que no haya colores sueltos en escenas.
- **Tests**: runner propio (`tests/run_tests.gd`) en vez de GUT, sin dependencias externas. `tools/check.sh` corre el import y los tests.
- **Paleta del pixel art**: además de los 8 colores fijos se usan los colores de mundo de `data/worlds.json` (verde, naranja, azul, marrón, gris) para naturaleza y detalles (pasto, árboles, agua, gato, libros). Dorado solo en recompensas (estrella, banda del sombrero, nodo completado), rojo solo en criaturas del Caos.
- **Sprites extra** además de los de CLAUDE.md: `candle_books_lit` (vela encendida para las pistas) y `star` (recompensa en la pantalla de resultado).
- **Filtro nearest** global en `project.godot` (`default_texture_filter=0`) para que todo el pixel art se vea nítido.
- **Pausa y resultado como overlays**: se agregan encima de la escena actual (CanvasLayer), así "Reintentar" después de un fallo cierra el resultado y deja el tablero como estaba (reintento inmediato).
- **Jugar con partida guardada**: pide confirmación antes de borrar el progreso. "Continuar" aparece solo si existe `user://save.json`.
- **Salir** no se muestra en la versión web (no se puede cerrar la pestaña desde el juego).
- **Esc en el mapa de sección** también abre la pausa (con "Mapa de mundos" y "Menú").
- **Pistas y XP**: cada pista baja la recompensa del nivel (50 − 10 por pista, mínimo 10); no se descuenta XP ya ganado. Máximo 3 pistas por nivel. El minijuego y el boss no tienen pistas y dan 100 y 200 XP.
- **Racha**: se actualiza al resolver cualquier casita (aunque sea repetida), comparando la fecha local `YYYY-MM-DD` con `last_played_day`.
- **Guardado ilegible** (JSON roto): se ignora con un aviso y se arranca con valores por defecto; el archivo se reescribe en el próximo guardado.
- **Mapa de sección**: grilla de 64 px generada con `SectionLayout` (determinista por mundo). El camino se calcula con BFS entre el inicio y la puerta de cada casita (la celda de abajo), y los árboles y el agua nunca se ponen pegados al camino, así todas las puertas son alcanzables. El mapa mide (x máx de casitas + 3) × 11 celdas y la cámara sigue al aprendiz.
- **Animación del aprendiz**: saltito de 2 frames al caminar y "respiración" (escala vertical) quieto, sin sprites extra.
- **Texturas en `_draw()`**: con el renderer de compatibilidad de Godot 4.7, una textura cargada dentro del primer `_draw()` se pinta blanca. Se cargan en `_ready()` y se redibuja un frame después.
- **Mapa de mundos**: la línea punteada se dibuja con `_draw()` (puntos cada 18 px), en lavanda hasta donde llegaste y gris después. `current_world` del guardado es donde está parado el aprendiz; si es menor que el último mundo desbloqueado (porque venciste un boss), al abrir el mapa camina por la línea hasta el nuevo nodo, que aparece con un "pop", y se guarda.
- **Mundos sin casitas**: si se llegaran a desbloquear, se muestran como "Próximamente" y no se puede entrar. (Hoy los 8 mundos tienen casitas.)
- **Casitas de boss**: el techo se tiñe rojizo cuando están disponibles, para distinguirlas (sin sprite extra).
- **Casitas de mundos placeholder** (2 y 3): abren "Próximamente" con los temas del mundo; el botón "Completar (debug)" solo existe si `OS.is_debug_build()` (en el editor sí, en un export release no).
- **Frascos sin restricción de tipo**: cada frasco muestra qué esencia espera ("esencia: int (número)"), pero acepta cualquier ficha, como una variable de Python. Si se mezclan tipos, el error aparece al Lanzar (Quimera Tipos). Si el frasco rechazara la ficha, la Quimera nunca podría aparecer.
- **Fichas de un solo uso**: cada ficha va a un frasco a la vez (por eso w1_l4 trae dos 7). Tocar una ficha la pone en el primer frasco vacío; tocar un frasco lo vacía; también se arrastra de un frasco a otro o de vuelta a la bandeja.
- **Correcto = valor y tipo**: se evalúa la expresión y se compara con `goal` (mismo valor y mismo tipo de Python: `True` no cuenta como `1`). No se compara contra `solution`; esas soluciones se usan solo en los tests para comprobar que cada nivel se puede resolver.
- **Sin operador elegido** en niveles con `OP`: se trata como SyntaxError (aparece el Gremlin Sintaxis).
- **Resultado distinto** (sin error): la "criatura" de la pantalla de fallo es el caldero, con "Obtuviste X, pero el caldero pedía Y".
- **Mensajes de error**: en español con el nombre de error de Python (`TypeError: no se puede sumar str y int`, `NameError: name 'bonus' is not defined`).
- **Evaluador** (`scripts/level/py_eval.gd`): además de lo pedido soporta `/ // % !=`, paréntesis, menos unario, `True/False/None` y `print/str/int/len`, para poder reutilizarlo en mundos siguientes.
- **Minijuego "Completa el hechizo"**: el código completado se ejecuta con el evaluador y se compara lo impreso con `output`. Así `5 = 5` da SyntaxError (Gremlin), `nombre = Ada` da NameError (Fantasma) y `4 + 3` da "imprimió 7, tenía que imprimir 12". Las fichas del minijuego se pueden reusar.
- **Boss**: cada ronda acertada baja un tercio de la barra de vida; un fallo muestra la criatura y permite reintentar la misma ronda. "Continuar" después de vencerlo va al mapa de mundos, donde el aprendiz camina al mundo 2.
- **Pistas ya pagadas**: si salís y volvés a un nivel, las pistas que ya pediste se muestran gratis.
- **Exportación web**: preset "Web" en `export_presets.cfg` sin threads (`variant/thread_support=false`), así no hacen falta las cabeceras COOP/COEP y alcanza con cualquier servidor estático. `include_filter="data/*.json"` mete el contenido en el `.pck`; `tests/` y `tools/` quedan afuera. Se exporta en modo release, así que el botón "Completar (debug)" no aparece en web.
- **Plantillas**: se instalaron solo las plantillas web de Godot 4.7.2 (`web_*.zip` y `version.txt`) en `~/Library/Application Support/Godot/export_templates/4.7.2.stable/`. Para exportar a otras plataformas, instalá el paquete completo desde el editor (Editor → Administrar plantillas de exportación).
- **Fuentes en web**: el navegador no tiene fuentes de respaldo, así que cualquier carácter que no esté en Fredoka/Nunito/Fira Code se ve como un cuadradito. Se reemplazaron `◂` y `−` y la flecha `→` usa Fira Code. Si agregás textos con símbolos nuevos, revisá que la fuente los tenga.
- **Splash de arranque** con el fondo noche y el grimorio, en vez del logo de Godot.

## Herramientas que quedaron en el repo

- `tools/check.sh`: import headless + todos los tests. Falla si hay errores de script.
- `tools/gen_sprites.py`: regenera el pixel art (`python3 tools/gen_sprites.py`).
- `tools/gen_theme.gd`: regenera `resources/ui_theme.tres` desde la paleta.
- `tools/screenshot.gd`: captura una escena con ventana (`godot --path . -s tools/screenshot.gd -- <escena> <salida.png> [mundo] [casita]`). Acepta `PY_COMPLETED`, `PY_XP`, `PY_EXPR` y `PY_SECONDS` como variables de entorno para preparar el estado.

## Lo que no se pudo hacer

- **GUT** no se instaló: se usó un runner propio sin dependencias (`tests/run_tests.gd`).

## Errores conocidos y limitaciones

- **Tablero del Frasco solo con mouse/táctil**: para poner fichas hay que arrastrar o tocar; todavía no hay forma de hacerlo solo con teclado. Los mapas sí funcionan con teclado.
- **Opciones**: el volumen es un placeholder (no hay audio todavía) y no se guarda entre sesiones.
- **Arte placeholder**: los sprites son pixel art generado; reemplazar cada `assets/sprites/<id>.png` por el arte final no requiere tocar código (mismo nombre; tamaños parecidos para que la escala cuadre).
- **Mapas de sección** del mundo 2 y 3 usan la misma disposición de casitas que el 1 (así está en `worlds.json`); solo cambia la decoración.
- **Tamaño del build web**: el `.wasm` del motor pesa ~40 MB (sin comprimir). Un servidor con gzip/brotli lo baja mucho.
- **Avisos al cerrar los tests**: Godot imprime algunos avisos de recursos "leaked" al salir del modo headless; son del cierre del proceso, no fallas de los tests.

## Mundo 2 (agregado después)

- **Mecánica de if/elif/else elegida: la Encrucijada** (ver `docs/DISENO.md` §4b). Reusa el tablero del Frasco (`FrascoBoard`): si el nivel tiene `"mechanic": "encrucijada"`, en lugar del caldero se muestra `CrossroadsView` con una rama por cada `branches[i]`; una rama sin `cond` es el `else`. Las condiciones pueden llevar `OP` para que el jugador elija el operador, aunque los niveles actuales no lo usan.
- **Evaluador ampliado**: comparaciones `< > <= >=` (encadenadas como en Python), `and`/`or`/`not` con cortocircuito y devolviendo un operando como Python, bloques `if/elif/else` con sangría en `PyEval.run`, e `IndentationError`. Comparar número con texto da `TypeError: no se puede comparar int y str con >`.
- **Bola de cristal**: la respuesta correcta se calcula ejecutando el código de la ronda; los tests verifican que exactamente una opción coincide. La "criatura" de una predicción equivocada es la bola misma (no es un bug, es un error de lectura).
- **Textos del boss en el JSON**: `taunt` (frase al lado del boss) y `victory` (mensaje al vencerlo) en `boss_fight`; se agregaron también al Gremlin.
- **Mundo 3** pasa a ser el único placeholder con casitas ("Próximamente").
- **Sprites nuevos**: `guardian_puerta` (armadura roja con escudo-puerta y llave) y `crystal_ball`.
- **Pendiente propuesto, no hecho**: guiar la mirada en el nivel 1 (que las fichas pulsen al empezar y el botón Lanzar cuando los frascos están llenos), para que la primera pantalla se sienta menos cargada sin sacar nada.

## Más dificultad y escribir código (agregado después)

- **Público objetivo**: primer año de facultad (~18 años). Se reescribió el contenido de los mundos 1 y 2 con una base más exigente (ver `docs/DISENO.md` §4a, §9 y §9b).
- **Mecánica nueva "Escribí el hechizo"** (`mechanic: "codigo"`, ver DISENO §4c): editor `CodeEdit` nativo de Godot, no Monaco (Monaco sigue fuera del alcance). Funciona igual en la versión web.
- **Corrector**: cada caso de prueba trae entradas para `input()` y la salida esperada. Se comparan las salidas ignorando espacios al final de las líneas. Un test (`test_mitad_escribir_codigo`) asegura que en cada mundo al menos la mitad de los desafíos (sin contar el minijuego) sea de código, y otro que la solución de cada ejercicio pase y el código inicial no.
- **`input()` no imprime el mensaje**: `input("Edad: ")` funciona, pero el mensaje no aparece en la salida, para que los casos de prueba comparen solo lo que imprime `print`. Está aclarado en las consignas.
- **XP**: los niveles de código valen 80 (campo `xp` en el JSON); las pistas siguen costando 10.
- **Pistas**: ahora se ve solo la última pista pedida (las de código son más largas); tocando el globo se repasan las anteriores.
- **Evaluador**: se agregó lo necesario para estos ejercicios (`input`, `float`, `round` con redondeo al par como Python, `abs`, `max`, `min`, `**`, `+=`, formatos `{x:.2f}`, `{x:,}`, `{x:>5}`, `{x:.1%}`, métodos de texto y `print(sep=, end=)`). Los float se imprimen igual que en Python (`0.30000000000000004`). Todavía no hay bucles, listas ni funciones propias: llegan con los mundos 3 a 6.
- **Frascos "any"**: en el nivel del hongo sabio los frascos aceptan cualquier tipo (`"accepts": "any"`).
- **Bola de cristal**: una opción puede ser el nombre de un error (`TypeError`); la respuesta correcta sigue saliendo de ejecutar el código.
- **Herramienta**: `tools/format_json.py` deja `data/worlds.json` prolijo después de editarlo.

## Mundo 3 (agregado después)

- **Bucles en el evaluador**: `while`, `for` sobre `range()` o un texto, `break`, `continue`, `pass`, `else` en los bucles, `in`/`not in`, `range` con paso, `sum` y `len` de un range. Todavía sin listas ni funciones propias (mundos 4 y 6).
- **Bucle infinito**: Python se colgaría; el evaluador corta a los 20.000 pasos con el error del juego `BucleInfinito` y aparece el **Ouroboros**. No es un error real de Python y así lo dice el mensaje.
- **`sum()`** por ahora solo acepta un `range` (no hay listas todavía).
- **Duelo de Bugs** (`kind: "duelo_de_bugs"`): cada arreglo reemplaza una línea (`{"line", "text"}`); un test verifica que el código con el bug no anda y que exactamente un arreglo lo cura. La sangría se muestra con `·` en los botones.
- **Mundo 4** quedaba como "Próximamente"; ya tiene contenido (ver más abajo).

## Publicación en Vercel

- **URL**: https://pythoria-eta.vercel.app (proyecto `pythoria` en la cuenta de Vercel de Rosario). Es pública.
- **Cómo se publica**: `tools/deploy_web.sh` exporta la versión web y sube `build/web/` con la CLI de Vercel (`vercel deploy --prod`). Vercel no compila Godot, así que no está conectado al repo de GitHub: después de cambiar algo hay que correr el script (o `--preview` para una URL de prueba).
- **Build release**: el botón "Completar (debug)" no aparece en la web, y el progreso de cada jugador vive en su navegador.
- **Caché**: todos los archivos se publican con `Cache-Control: max-age=0, must-revalidate`, y además `index.pck` se renombra con un hash de su contenido (`index-<hash>.pck`) en cada publicación. El juego baja el paquete por código y una recarga normal no siempre salta la caché; con un nombre nuevo el navegador no puede usar una copia vieja. `tools/deploy_web.sh --build-only` exporta sin publicar.
- **Modo revisor** (hecho): `?revisor=1` en la URL, el interruptor de Opciones o `-- --revisor`. Abre todos los mundos que tienen casitas y todas sus casitas, sin guardar nada ni mover al aprendiz. Completar casitas en ese modo sí suma XP y progreso real, como jugando normal.
- **CI** (`.github/workflows/ci.yml`): en cada push y PR instala Godot 4.7.2 para Linux y corre `tools/check.sh`. En `main`, si los tests pasan, descarga las plantillas web (~1.2 GB la primera vez, después quedan en la caché de Actions), exporta y publica con `tools/deploy_web.sh` usando los secretos `VERCEL_TOKEN`, `VERCEL_ORG_ID` y `VERCEL_PROJECT_ID`. Sin secretos, el paso de publicación se saltea con un aviso.
- **El proyecto de Vercel no está conectado al repo** a propósito: Vercel no puede compilar Godot, así que si se conecta, cada push dispararía un build que falla. Publica GitHub Actions.
- **Clon limpio**: la primera importación de Godot tira errores falsos (carga el tema antes que las fuentes); `tools/check.sh` hace una pasada previa cuando no existe `.godot/`.
- **Vercel conectado al repo**: se puede tener conectado (sirve para ver los commits en el panel de Vercel), pero `vercel.json` en la raíz desactiva los deploys automáticos por push (`git.deploymentEnabled: false`). Si no, Vercel publica los archivos fuente tal cual (sin exportar Godot) y la página da 404. Publica siempre GitHub Actions o `tools/deploy_web.sh`.

## Mundos 4 a 8 (agregado después)

- **Evaluador ampliado** (`scripts/level/py_eval.gd`): listas, tuplas, slicing, diccionarios, sets, comprensiones, `def`/`return`/`global`/`lambda` (con `UnboundLocalError` y valores por defecto compartidos como en Python), `try`/`except`/`else`/`finally`, `raise`, `with open(...)`, `del`, `assert`, `str.format`, y funciones como `sorted` (estable, con `key` y `reverse`), `enumerate`, `zip`, `map`, `filter`, `isinstance`, `type`. Antes de correr se revisa la sintaxis de todo el programa (como Python: un SyntaxError no imprime nada). Se aceptan líneas partidas adentro de paréntesis, comentarios al final de una línea, `if x: algo` en una sola línea y nombres con tilde o ñ.
- **Comparado con Python real**: `tools/py_diff.py` corre los mismos programas en el evaluador y en Python y muestra las diferencias. El contenido de los mundos 4 a 8 se armó calculando las salidas esperadas con Python real.
- **Límites conocidos del evaluador**:
  - Los enteros son de 64 bits: `2 ** 100` no da lo mismo que en Python. El contenido no usa números tan grandes (`factorial(20)` es el máximo).
  - Los sets se recorren en el orden en que se agregaron; Python usa otro orden (según el hash). Por eso el contenido siempre los pasa por `sorted()` antes de imprimirlos.
  - `d.keys()`, `d.items()`, `map()`, `zip()`, `enumerate()` devuelven listas: andan igual en un `for`, pero `print(d.keys())` no muestra `dict_keys([...])`.
  - No hay clases, `import`, `*args`, `nonlocal`, generadores ni `yield` (la POO queda fuera de este prototipo). `import` da un aviso.
  - La recursión se corta a las **60** llamadas anidadas (Python corta a 1000), para no pasarse de la pila de GDScript. Para eso se subió `debug/settings/gdscript/max_call_stack` a 4096 en `project.godot`.
  - `print(f)` de una función muestra `<function f>` sin la dirección de memoria.
- **Archivos**: son en memoria. Cada caso de prueba trae los suyos (`files`) y puede pedir cómo tienen que quedar (`files_out`). No se toca el disco del jugador.
- **Mecánicas nuevas**: valores fijos en el Frasco (`given`), meta de cualquier tipo (`"type": "expr"`), "Ordena el conjuro" (escena `order_spell`), "Trivia del aula" (usa la escena de la bola de cristal con otro texto y el búho), `forbid` en los ejercicios de código, y `vars` para variables ya definidas en un caso. Ver `docs/DISENO.md` §4d a §4g.
- **Criaturas por error**: IndexError → Espectro del Índice, KeyError → Archivista del Caos, RecursionError → Espejo Infinito, FileNotFoundError y otros errores sin atrapar → Hechizo Rebotado, UnboundLocalError → Fantasma Sin Nombre.
- **Sprites nuevos**: `espectro_indice`, `archivista_caos`, `hechicero_espagueti`, `hechizo_rebotado`, `espejo_infinito` y `scroll` (pergamino del minijuego).
- **Mapas de sección**: cada mundo nuevo tiene sus casitas en otras posiciones (ya no repiten la disposición del mundo 1).
- **"Próximamente"**: ya no hay mundos sin casitas. La pantalla y el estado del mapa siguen en el código (y en los tests, sacándole las casitas al mundo 4 durante la prueba) por si se agrega un mundo nuevo vacío.
- **Por verificar a mano en la web**: la recursión profunda (mundo 8) se probó en Godot de escritorio; en el navegador el build release no tiene el límite de pila de GDScript y debería andar igual, pero conviene jugar el mundo 8 en la URL publicada.
- **Fin del juego**: al vencer al Espejo Infinito se muestra el mensaje de victoria y se vuelve al mapa; no hay una pantalla de créditos.

## Ranking de demostración (agregado después)

- **Botón "Ranking"** en el menú principal: abre el "Salón de la fama" con aprendices **inventados** (`data/leaderboard_demo.json`) más el jugador real ("Vos", en dorado), ordenados por XP y racha. Lo arma `scripts/ui/leaderboard.gd`. Dice en pantalla que es de demostración.
- **Pendiente**: el ranking real compartido entre jugadores necesita backend (base de datos + API + nombre de jugador). Sigue siendo de una etapa posterior.
