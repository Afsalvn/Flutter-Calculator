import 'dart:math';
import 'package:math_expressions/math_expressions.dart';

class CalculatorLogic {
  static String calculate(String expression, {bool isDegree = false}) {
    try {
      String parsedExpression = expression;

      // 1. Handle log FIRST (before 'e' replacement corrupts function names)
      //    User types log(x) meaning log base 10. math_expressions uses
      //    Log(base, arg), so we convert log(x) -> log(10,x).
      parsedExpression = _rewriteLog(parsedExpression);

      // 2. Now safe to do symbol replacements
      parsedExpression = parsedExpression
          .replaceAll('x', '*')
          .replaceAll('÷', '/')
          .replaceAll('π', '3.141592653589793');

      // 3. Replace standalone 'e' (Euler's number) but NOT 'e' inside words
      //    like 'exp', 'sqrt', etc.
      parsedExpression = parsedExpression.replaceAllMapped(
        RegExp(r'(?<![a-zA-Z])e(?![a-zA-Z])'),
        (m) => '2.718281828459045',
      );

      GrammarParser p = GrammarParser();
      Expression exp = p.parse(parsedExpression);
      ContextModel cm = ContextModel();

      // 4. AST transform for degree mode trig functions
      Expression transformed = _transform(exp, isDegree);

      num eval = RealEvaluator(cm).evaluate(transformed);

      if (eval.isInfinite || eval.isNaN) {
        return 'Error';
      }

      // Remove decimal if it's a whole number
      if (eval % 1 == 0) {
        return eval.toInt().toString();
      }
      return eval.toStringAsFixed(8)
          .replaceAll(RegExp(r"([.]*0+)(?!.*\d)"), "");
    } catch (e) {
      return 'Error';
    }
  }

  /// Rewrites `log(...)` -> `log(10,...)` so the parser creates a
  /// two-argument Log(base=10, arg) node.  Handles nested parentheses.
  static String _rewriteLog(String input) {
    final buf = StringBuffer();
    int i = 0;
    while (i < input.length) {
      // Look for the literal substring 'log('
      if (i + 4 <= input.length && input.substring(i, i + 4) == 'log(') {
        // Make sure it's not part of a longer word (e.g. 'blog(')
        bool standalone = (i == 0 || !RegExp(r'[a-zA-Z]').hasMatch(input[i - 1]));
        if (standalone) {
          buf.write('log(10,');
          i += 4; // skip past 'log('
          continue;
        }
      }
      buf.write(input[i]);
      i++;
    }
    return buf.toString();
  }

  /// Recursively transforms the AST to inject degree→radian conversion
  /// for trig functions when [isDegree] is true.
  static Expression _transform(Expression exp, bool isDegree) {
    if (exp is Number) return exp;
    if (exp is Variable) return exp;

    if (exp is UnaryMinus) return UnaryMinus(_transform(exp.exp, isDegree));

    if (exp is Plus) {
      return Plus(
          _transform(exp.first, isDegree), _transform(exp.second, isDegree));
    }
    if (exp is Minus) {
      return Minus(
          _transform(exp.first, isDegree), _transform(exp.second, isDegree));
    }
    if (exp is Times) {
      return Times(
          _transform(exp.first, isDegree), _transform(exp.second, isDegree));
    }
    if (exp is Divide) {
      return Divide(
          _transform(exp.first, isDegree), _transform(exp.second, isDegree));
    }
    if (exp is Power) {
      return Power(
          _transform(exp.first, isDegree), _transform(exp.second, isDegree));
    }

    if (exp is Sqrt) return Sqrt(_transform(exp.arg, isDegree));
    if (exp is Ln) return Ln(_transform(exp.arg, isDegree));
    if (exp is Log) {
      return Log(
          _transform(exp.base, isDegree), _transform(exp.arg, isDegree));
    }

    if (exp is Sin) {
      Expression arg = _transform(exp.arg, isDegree);
      return isDegree ? Sin(arg * Number(pi / 180)) : Sin(arg);
    }
    if (exp is Cos) {
      Expression arg = _transform(exp.arg, isDegree);
      return isDegree ? Cos(arg * Number(pi / 180)) : Cos(arg);
    }
    if (exp is Tan) {
      Expression arg = _transform(exp.arg, isDegree);
      return isDegree ? Tan(arg * Number(pi / 180)) : Tan(arg);
    }

    return exp; // Fallback for any unhandled node type
  }
}
