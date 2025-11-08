import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(CalculatorApp());
}

class CalculatorApp extends StatefulWidget {
  const CalculatorApp({super.key});

  @override
  _CalculatorAppState createState() => _CalculatorAppState();
}

class _CalculatorAppState extends State<CalculatorApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: AppBarTheme(
          color: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20),
        ),
        textTheme: TextTheme(
          displayLarge: TextStyle(color: Colors.black, fontSize: 48),
          bodyLarge: TextStyle(color: Colors.black, fontSize: 24),
          labelLarge: TextStyle(color: Colors.black),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.grey,
          brightness: Brightness.light,
        ),
        useMaterial3: false,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: AppBarTheme(
          color: Colors.black,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
        ),
        textTheme: TextTheme(
          displayLarge: TextStyle(color: Colors.white, fontSize: 48),
          bodyLarge: TextStyle(color: Colors.white, fontSize: 24),
          labelLarge: TextStyle(color: Colors.white),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.grey,
          brightness: Brightness.dark,
        ),
        useMaterial3: false,
      ),
      themeMode: _themeMode,
      home: CalculatorScreen(
        toggleTheme: _toggleTheme,
        isDarkTheme: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkTheme;

  CalculatorScreen({required this.toggleTheme, required this.isDarkTheme});

  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String output = "0"; // Main display output (formatted)
  String _output = "0"; // Internal raw output for calculations
  String _expression = ""; // NEW: Upper expression display
  double num1 = 0.0;
  String operand = "";
  bool _operationPerformed = false;

  void _handleButtonPress(String buttonText) {
    if (buttonText == "Ac") {
      _output = "0";
      num1 = 0.0;
      operand = "";
      _operationPerformed = false;
      _expression = ""; // FIX: Clear the expression
    } else if (buttonText == ".") {
      if (_operationPerformed) {
        _output = "0."; // FIX: Ensure '.' appears immediately after operation
        _operationPerformed = false;
      } else if (!_output.contains(".")) {
        _output += ".";
      }
    } else if (buttonText == "+" ||
        buttonText == "-" ||
        buttonText == "*" ||
        buttonText == "/") {
      if (operand.isNotEmpty && _operationPerformed == false) {
        _calculate();
      }

      num1 = double.tryParse(_output) ?? 0.0;
      operand = buttonText;
      _operationPerformed = true;

      // FIX: Display the number and operator in the upper expression area
      _expression = "${_formatResult(num1.toString())} $operand";
    } else if (buttonText == "=") {
      _calculate();
      operand = "";
      _expression = ""; // FIX: Clear expression after equals
    } else {
      if (_operationPerformed) {
        _output = buttonText;
        _operationPerformed = false;
      } else if (_output == "0") {
        _output = buttonText;
      } else {
        _output += buttonText;
      }
    }

    setState(() {
      output = _formatResult(_output);
    });
  }

  void _calculate() {
    double num2 = double.tryParse(_output) ?? 0.0;
    double result = 0.0;

    if (operand.isEmpty) return;

    if (operand == "+") {
      result = num1 + num2;
    } else if (operand == "-") {
      result = num1 - num2;
    } else if (operand == "*") {
      result = num1 * num2;
    } else if (operand == "/") {
      if (num2 != 0) {
        result = num1 / num2;
      } else {
        _output = "Error";
        num1 = 0.0;
        operand = "";
        _operationPerformed = true;
        return;
      }
    }

    _output = result.toString();
    num1 = result;
    _operationPerformed = true;
  }

  String _formatResult(String rawOutput) {
    if (rawOutput == "Error") return "Error";

    // Check for immediate dot display (for '.')
    if (rawOutput.endsWith('.')) {
      return rawOutput;
    }

    double? val = double.tryParse(rawOutput);
    if (val != null) {
      if (val % 1 == 0) {
        return val.toInt().toString();
      }
      return val.toStringAsFixed(min(8, val.toString().split('.').last.length));
    }
    return rawOutput;
  }

  Widget _buildButton(
    String buttonText, {
    bool isWide = false,
    bool isOperator = false,
  }) {
    Color buttonColor = widget.isDarkTheme
        ? Color(0xFF2E2E2E)
        : Color(0xFFF0F0F0);
    Color textColor = widget.isDarkTheme ? Colors.white : Colors.black;

    if (isOperator || buttonText == "Ac") {
      buttonColor = widget.isDarkTheme ? Color(0xFF4A4A4A) : Color(0xFFE0E0E0);
    }
    if (buttonText == "=") {
      buttonColor = widget.isDarkTheme ? Color(0xFF6A6A6A) : Color(0xFFC0C0C0);
    }

    return Expanded(
      flex: isWide ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: InkWell(
          onTap: () => _handleButtonPress(buttonText),
          borderRadius: BorderRadius.circular(16.0),
          child: Container(
            height: 70.0,
            decoration: BoxDecoration(
              color: buttonColor,
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(
                color: widget.isDarkTheme ? Colors.white12 : Colors.black12,
              ),
            ),
            child: Center(
              child: Text(
                buttonText,
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.arrow_back),
        title: Text('Calculator'),
        actions: [
          Switch(
            value: widget.isDarkTheme,
            onChanged: (value) => widget.toggleTheme(),
            activeColor: widget.isDarkTheme ? Colors.white : Colors.black,
            inactiveTrackColor: Colors.grey[400],
            inactiveThumbColor: Colors.grey[600],
          ),
          IconButton(icon: Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Container(
              alignment: Alignment.bottomRight,
              padding: EdgeInsets.all(24.0),
              margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              decoration: BoxDecoration(
                border: Border.all(
                  color: widget.isDarkTheme ? Colors.white38 : Colors.black38,
                ),
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // NEW: Upper expression display
                  Text(
                    _expression,
                    style: TextStyle(
                      fontSize: 30.0, // Smaller than main output
                      fontWeight: FontWeight.w300,
                      color: Theme.of(
                        context,
                      ).textTheme.bodyLarge!.color!.withOpacity(0.6),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                  ),
                  Text(
                    output, // Main result display
                    style: TextStyle(
                      fontSize: 60.0,
                      fontWeight: FontWeight.w300,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _buildButton("Ac", isWide: true, isOperator: true),
                    _buildButton("/", isOperator: true),
                  ],
                ),
                Row(
                  children: <Widget>[
                    _buildButton("1"),
                    _buildButton("2"),
                    _buildButton("3"),
                    _buildButton("*", isOperator: true),
                  ],
                ),
                Row(
                  children: <Widget>[
                    _buildButton("4"),
                    _buildButton("5"),
                    _buildButton("6"),
                    _buildButton("-", isOperator: true),
                  ],
                ),
                Row(
                  children: <Widget>[
                    _buildButton("7"),
                    _buildButton("8"),
                    _buildButton("9"),
                    _buildButton("+", isOperator: true),
                  ],
                ),
                Row(
                  children: <Widget>[
                    _buildButton("."),
                    _buildButton("0"),
                    _buildButton("=", isWide: true),
                  ],
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
