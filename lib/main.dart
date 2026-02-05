import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Configuración del tema oscuro
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const CalculatorPage(),
    );
  }
}

// PÁGINA PRINCIPAL DE LA CALCULADORA
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

// ESTADO DE LA CALCULADORA
class _CalculatorPageState extends State<CalculatorPage> {
  // Variables de estado para almacenar la expresión y el resultado
  String _expression = ""; // Expresión matemática ingresada
  String _result = "0"; // Resultado calculado

  // MANEJO DE EVENTOS DE BOTONES
  void _onPressed(String text) {
    setState(() {
      if (text == "C") {
        // Limpiar todo
        _expression = "";
        _result = "0";
      } else if (text == "=") {
        // Evaluar la expresión
        _evaluate();
      } else if (text == "⌫") {
        // Eliminar último carácter (backspace)
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else {
        // Agregar carácter a la expresión
        _expression += text;
      }
    });
  }

  // EVALUACIÓN DE EXPRESIONES MATEMÁTICAS
  void _evaluate() {
    if (_expression.isEmpty) return;

    try {
      // Validación: división por cero
      if (_expression.contains('/0')) {
        _result = "Error: Div/0";
        return;
      }

      // Preparar expresión para el parser (reemplazar 'x' por '*')
      String finalExpression = _expression.replaceAll('x', '*');

      // Usar la biblioteca math_expressions para evaluar
      Parser p = Parser();
      Expression exp = p.parse(finalExpression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      // Formatear resultado: eliminar decimales innecesarios
      _result = eval.toStringAsFixed(eval.truncateToDouble() == eval ? 0 : 2);
    } catch (e) {
      // Manejo de errores generales
      _result = "Error";
    }
  }

  // WIDGET PARA CREAR BOTONES DE TEXTO
  Widget _buildTextButton(
    String text, {
    Color? bgColor, // Color de fondo personalizado
    bool isOperation = false, // Si es botón de operación (+, -, *, /)
    bool isEquals = false, // Si es el botón igual (=)
    bool isSpecial = false, // Si es botón especial (C, ⌫)
  }) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    // Ajustar tamaño según orientación
    double fontSize = isLandscape ? 16.0 : 25.0;
    double verticalPadding = isLandscape ? 12 : 16;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            // Color de fondo (personalizado o predeterminado)
            backgroundColor: bgColor ?? Theme.of(context).colorScheme.surface,
            // Color del texto según tipo de botón
            foregroundColor: isEquals
                ? Colors
                      .white // Texto blanco para botón igual
                : (isOperation || isSpecial
                      ? Theme.of(context)
                            .colorScheme
                            .primary // Color primario
                      : Theme.of(
                          context,
                        ).colorScheme.onSurface), // Color normal
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            shadowColor: Theme.of(context).colorScheme.shadow,
          ),
          onPressed: () => _onPressed(text),
          child: Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              // Negrita para botones importantes
              fontWeight: isOperation || isEquals || isSpecial
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  // DISEÑO PARA ORIENTACIÓN VERTICAL
  Widget _buildPortraitLayout(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 180,
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Expresión actual
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: false,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _expression,
                      style: TextStyle(
                        fontSize: 22,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.7),
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Resultado
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: false,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      _result,
                      style: TextStyle(
                        // Tamaño de fuente adaptable según longitud
                        fontSize: _result.length > 10 ? 38 : 52,
                        fontWeight: FontWeight.bold,
                        // Color rojo para errores, primario para resultados normales
                        color: _result.contains("Error")
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // ÁREA DE BOTONES (DISPOSICIÓN EN FILAS)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildTextButton("(", isOperation: true),
                    _buildTextButton(")", isOperation: true),
                    _buildTextButton(
                      "C",
                      bgColor: Theme.of(
                        context,
                      ).colorScheme.error.withAlpha(51), // Fondo rojo claro
                      isSpecial: true,
                    ),
                    _buildTextButton(
                      "⌫",
                      bgColor: Theme.of(
                        context,
                      ).colorScheme.secondary.withAlpha(51), // Fondo secundario
                      isSpecial: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildTextButton("7"),
                    _buildTextButton("8"),
                    _buildTextButton("9"),
                    _buildTextButton("/", isOperation: true),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildTextButton("4"),
                    _buildTextButton("5"),
                    _buildTextButton("6"),
                    _buildTextButton("*", isOperation: true),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildTextButton("1"),
                    _buildTextButton("2"),
                    _buildTextButton("3"),
                    _buildTextButton("-", isOperation: true),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildTextButton("0"),
                    _buildTextButton(".", isOperation: true),
                    _buildTextButton(
                      "=",
                      bgColor: Theme.of(context).colorScheme.primary,
                      isEquals: true,
                    ),
                    _buildTextButton("+", isOperation: true),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // DISEÑO PARA ORIENTACIÓN HORIZONTAL
  Widget _buildLandscapeLayout(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Container(
            height: MediaQuery.of(context).size.height * 0.2,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Resultado
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.3,
                        ),
                        child: Text(
                          _result,
                          style: TextStyle(
                            fontSize: _result.length > 15 ? 24 : 34,
                            fontWeight: FontWeight.bold,
                            color: _result.contains("Error")
                                ? Theme.of(context).colorScheme.error
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Expresión
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: false,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.4,
                        ),
                        child: Text(
                          _expression,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 20,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 2),
          // BOTONES
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GridView.count(
                        crossAxisCount: 3,
                        mainAxisSpacing: 1,
                        crossAxisSpacing: 1,
                        childAspectRatio: 2.9,
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          _buildTextButton("7"),
                          _buildTextButton("8"),
                          _buildTextButton("9"),
                          _buildTextButton("4"),
                          _buildTextButton("5"),
                          _buildTextButton("6"),
                          _buildTextButton("1"),
                          _buildTextButton("2"),
                          _buildTextButton("3"),
                          _buildTextButton("0"),
                          _buildTextButton(".", isOperation: true),
                          _buildTextButton(
                            "=",
                            bgColor: Theme.of(context).colorScheme.primary,
                            isEquals: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: GridView.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 1,
                        crossAxisSpacing: 1,
                        childAspectRatio: 2,
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          _buildTextButton(
                            "C",
                            bgColor: Theme.of(
                              context,
                            ).colorScheme.error.withAlpha(51),
                            isSpecial: true,
                          ),
                          _buildTextButton(
                            "⌫",
                            bgColor: Theme.of(
                              context,
                            ).colorScheme.secondary.withAlpha(51),
                            isSpecial: true,
                          ),
                          _buildTextButton("(", isOperation: true),
                          _buildTextButton(")", isOperation: true),
                          _buildTextButton("+", isOperation: true),
                          _buildTextButton("-", isOperation: true),
                          _buildTextButton("*", isOperation: true),
                          _buildTextButton("/", isOperation: true),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // CONSTRUCCIÓN PRINCIPAL DEL WIDGET
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OrientationBuilder(
        // Seleccionar layout según orientación del dispositivo
        builder: (context, orientation) {
          return Container(
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(
              child: orientation == Orientation.portrait
                  ? _buildPortraitLayout(context) // Vertical
                  : _buildLandscapeLayout(context), // Horizontal
            ),
          );
        },
      ),
    );
  }
}
