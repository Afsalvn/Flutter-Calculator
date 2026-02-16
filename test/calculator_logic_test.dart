
import 'package:flutter_test/flutter_test.dart';
import 'package:calculator_app/utils/calculator_logic.dart';
import 'dart:math';

void main() {
  group('Calculator Logic Tests', () {
    test('Basic Arithmetic', () {
      expect(CalculatorLogic.calculate('2+2'), '4');
      expect(CalculatorLogic.calculate('10-3'), '7');
      expect(CalculatorLogic.calculate('5x3'), '15'); // checking x replacement
      expect(CalculatorLogic.calculate('10÷2'), '5'); // checking ÷ replacement
    });

    test('Trigonometry in Degrees', () {
      // sin(30) should be 0.5
      expect(CalculatorLogic.calculate('sin(30)', isDegree: true), '0.5');
      // cos(60) should be 0.5
      expect(CalculatorLogic.calculate('cos(60)', isDegree: true), '0.5');
      // tan(45) should be 1
      expect(CalculatorLogic.calculate('tan(45)', isDegree: true), '1');
    });

    test('Trigonometry in Radians', () {
      // sin(pi/6) should be 0.5
      // input string uses 'π' because UI sends 'π'
      expect(CalculatorLogic.calculate('sin(π/6)', isDegree: false), '0.5');
      expect(CalculatorLogic.calculate('tan(π/4)', isDegree: false), '1');
    });

    test('Logarithms', () {
      // log(100) base 10 should be 2
      expect(CalculatorLogic.calculate('log(100)'), '2');
      // ln(e) should be 1. UI sends 'e'
      expect(CalculatorLogic.calculate('ln(e)'), '1');
    });

    test('Roots and Powers', () {
      expect(CalculatorLogic.calculate('sqrt(16)'), '4');
      expect(CalculatorLogic.calculate('2^3'), '8');
    });

    test('Complex Expressions', () {
      // 2 + 3 * 4 = 14
      expect(CalculatorLogic.calculate('2+3x4'), '14');
      // (2+3)*4 = 20
      expect(CalculatorLogic.calculate('(2+3)x4'), '20');
    });

    test('Error Handling', () {
      expect(CalculatorLogic.calculate('1÷0'), 'Error');
      expect(CalculatorLogic.calculate('sqrt(-1)'), 'Error');
    });
  });
}
