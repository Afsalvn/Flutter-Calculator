import 'package:flutter/material.dart';
import '../widgets/calculator_button.dart';
import '../utils/calculator_logic.dart';

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome>
    with SingleTickerProviderStateMixin {
  String _input = '';
  String _result = '0';
  bool _isDegree = true;
  bool _isScientific = false;
  List<String> _history = [];

  late AnimationController _expandController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggleScientific() {
    setState(() {
      _isScientific = !_isScientific;
      if (_isScientific) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });
  }

  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'C') {
        _input = '';
        _result = '0';
      } else if (buttonText == '⌫') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
      } else if (buttonText == '=') {
        _calculateAndStore();
      } else if (buttonText == 'History') {
        _showHistory();
      } else if (buttonText == 'Deg' || buttonText == 'Rad') {
        _isDegree = !_isDegree;
      } else if (['sin', 'cos', 'tan', 'log', 'ln', 'sqrt']
          .contains(buttonText)) {
        _input += '$buttonText(';
      } else {
        _input += buttonText;
      }
    });
  }

  void _calculateAndStore() {
    String finalResult =
        CalculatorLogic.calculate(_input, isDegree: _isDegree);
    setState(() {
      _result = finalResult;
      if (_result != 'Error') {
        _history.insert(0, '$_input = $_result');
        if (_history.length > 50) _history.removeLast();
      }
    });
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'History',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _history.isEmpty
                    ? const Center(
                        child: Text('No history yet',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(_history[index],
                                style: const TextStyle(color: Colors.white)),
                            onTap: () {
                              Navigator.pop(context);
                              setState(() {
                                List<String> parts =
                                    _history[index].split(' = ');
                                if (parts.length > 1) {
                                  _input += parts[1];
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Button builder ──────────────────────────────────────────────────

  Widget _buildButton(String text,
      {Color? bgColor, Color? textColor, double fontSize = 24}) {
    Color bg = bgColor ?? Colors.grey[850]!;
    Color txt = textColor ?? Colors.white;

    if (['C', '⌫'].contains(text)) {
      bg = const Color(0xFF424242);
      txt = Colors.white;
    } else if (['%', '÷'].contains(text)) {
      bg = const Color(0xFF424242);
      txt = Colors.white;
    } else if (['x', '-', '+', '='].contains(text)) {
      bg = Colors.orange;
    } else if ([
      'sin', 'cos', 'tan', 'log', 'ln', 'sqrt', '^', '(', ')', 'Deg', 'Rad'
    ].contains(text)) {
      bg = const Color(0xFF2C2C2C);
      txt = const Color(0xFF64FFDA);
      fontSize = 17;
    }

    // Highlight active Deg/Rad toggle
    if (text == 'Deg' && _isDegree) {
      bg = const Color(0xFF64FFDA);
      txt = Colors.black;
    }
    if (text == 'Rad' && !_isDegree) {
      bg = const Color(0xFF64FFDA);
      txt = Colors.black;
    }

    return CalculatorButton(
      label: text,
      backgroundColor: bg,
      textColor: txt,
      fontSize: fontSize,
      padding: const EdgeInsets.all(10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      onPressed: () => _onButtonPressed(text),
    );
  }

  Widget _buildRow(List<String> texts) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: texts.map((text) => _buildButton(text)).toList(),
      ),
    );
  }

  // ── Layout ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar: DEG/RAD indicator, history, expand toggle ──
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
              child: Row(
                children: [
                  // Mode indicator
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _isDegree ? 'DEG' : 'RAD',
                      style: const TextStyle(
                          color: Color(0xFF64FFDA),
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ),
                  const Spacer(),
                  // History button
                  IconButton(
                    icon: const Icon(Icons.history, color: Colors.white70),
                    onPressed: _showHistory,
                    tooltip: 'History',
                  ),
                  // Scientific toggle
                  IconButton(
                    icon: AnimatedRotation(
                      turns: _isScientific ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        _isScientific
                            ? Icons.keyboard_arrow_up
                            : Icons.science_outlined,
                        color: _isScientific
                            ? const Color(0xFF64FFDA)
                            : Colors.white70,
                      ),
                    ),
                    onPressed: _toggleScientific,
                    tooltip: 'Scientific functions',
                  ),
                ],
              ),
            ),

            // ── Display ────────────────────────────────────────────
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Input expression
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _input.isEmpty ? ' ' : _input,
                        style:
                            const TextStyle(fontSize: 28, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Result
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _result,
                        style: const TextStyle(
                            fontSize: 52,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            const Divider(color: Colors.grey, height: 1),

            // ── Scientific panel (animated expand/collapse) ────────
            SizeTransition(
              sizeFactor: _expandAnimation,
              axisAlignment: -1.0,
              child: Column(
                children: [
                  _buildSciRow(['Deg', 'Rad', '(', ')']),
                  _buildSciRow(['sin', 'cos', 'tan', '^']),
                  _buildSciRow(['log', 'ln', 'sqrt', 'π']),
                ],
              ),
            ),

            // ── Basic keypad (always visible) ──────────────────────
            Expanded(
              flex: _isScientific ? 5 : 6,
              child: Column(
                children: [
                  _buildRow(['C', '⌫', '%', '÷']),
                  _buildRow(['7', '8', '9', 'x']),
                  _buildRow(['4', '5', '6', '-']),
                  _buildRow(['1', '2', '3', '+']),
                  _buildRow(['00', '0', '.', '=']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A non-expanding row used inside the animated scientific panel.
  Widget _buildSciRow(List<String> texts) {
    return SizedBox(
      height: 52,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: texts.map((text) => _buildButton(text)).toList(),
      ),
    );
  }
}
