import 'dart:math' as math;

/// Pure-Dart BODMAS expression parser and evaluator for Normal & Scientific Calculator.
class ExpressionEvaluator {
  const ExpressionEvaluator();

  double evaluate(String rawExpression, {bool isDegreeMode = true}) {
    final normalized = _normalize(rawExpression);
    if (normalized.isEmpty) {
      throw const FormatException('Empty expression');
    }
    final tokens = _tokenize(normalized);
    final rpn = _toRpn(tokens);
    return _evalRpn(rpn, isDegreeMode: isDegreeMode);
  }

  String _normalize(String expr) {
    return expr
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll(',', '')
        .replaceAll('√', 'sqrt')
        .replaceAll(' ', '')
        .trim();
  }

  List<_Token> _tokenize(String expr) {
    final raw = <_Token>[];
    int i = 0;

    while (i < expr.length) {
      final ch = expr[i];

      if (_isDigit(ch) || ch == '.') {
        final start = i;
        bool hasDot = ch == '.';
        i++;
        while (i < expr.length && (_isDigit(expr[i]) || expr[i] == '.')) {
          if (expr[i] == '.') {
            if (hasDot) {
              throw const FormatException('Invalid number format');
            }
            hasDot = true;
          }
          i++;
        }
        // Scientific notation e.g. 1e-5 or 2.5E+3
        if (i < expr.length && (expr[i] == 'e' || expr[i] == 'E')) {
          final nextIdx = i + 1;
          if (nextIdx < expr.length &&
              (_isDigit(expr[nextIdx]) ||
                  expr[nextIdx] == '+' ||
                  expr[nextIdx] == '-')) {
            i++;
            if (expr[i] == '+' || expr[i] == '-') i++;
            if (i >= expr.length || !_isDigit(expr[i])) {
              throw const FormatException('Invalid scientific notation');
            }
            while (i < expr.length && _isDigit(expr[i])) {
              i++;
            }
          }
        }
        final numStr = expr.substring(start, i);
        final val = double.tryParse(numStr);
        if (val == null || val.isNaN) {
          throw FormatException('Invalid number: $numStr');
        }
        raw.add(_Token(_TokenType.number, numStr, numberValue: val));
        continue;
      }

      if (ch == 'π') {
        raw.add(_Token(_TokenType.number, 'π', numberValue: math.pi));
        i++;
        continue;
      }

      if (_isAlpha(ch)) {
        final start = i;
        while (i < expr.length && (_isAlpha(expr[i]) || _isDigit(expr[i]))) {
          i++;
        }
        final ident = expr.substring(start, i).toLowerCase();
        if (ident == 'pi') {
          raw.add(_Token(_TokenType.number, 'pi', numberValue: math.pi));
        } else if (ident == 'e') {
          raw.add(_Token(_TokenType.number, 'e', numberValue: math.e));
        } else if (_supportedFunctions.contains(ident)) {
          raw.add(_Token(_TokenType.function, ident));
        } else {
          throw FormatException('Unknown identifier: $ident');
        }
        continue;
      }

      if (ch == '(') {
        raw.add(const _Token(_TokenType.leftParen, '('));
        i++;
        continue;
      }
      if (ch == ')') {
        raw.add(const _Token(_TokenType.rightParen, ')'));
        i++;
        continue;
      }
      if (ch == '!') {
        raw.add(const _Token(_TokenType.postfixOp, '!'));
        i++;
        continue;
      }
      if (ch == '%') {
        raw.add(const _Token(_TokenType.postfixOp, '%'));
        i++;
        continue;
      }
      if ('+-*/^'.contains(ch)) {
        final prev = raw.isEmpty ? null : raw.last;
        final isUnary = prev == null ||
            prev.type == _TokenType.operator ||
            prev.type == _TokenType.leftParen ||
            prev.type == _TokenType.function;
        if (isUnary && (ch == '-' || ch == '+')) {
          if (ch == '-') {
            raw.add(const _Token(_TokenType.unaryOp, 'neg'));
          }
          i++;
          continue;
        }
        raw.add(_Token(_TokenType.operator, ch));
        i++;
        continue;
      }

      throw FormatException('Unexpected character: $ch');
    }

    // Insert implicit multiplication: 2(3), (2)(3), 2pi, 2sin(30), )2, !2
    final result = <_Token>[];
    for (int j = 0; j < raw.length; j++) {
      final curr = raw[j];
      if (result.isNotEmpty) {
        final prev = result.last;
        final prevEndsValue = prev.type == _TokenType.number ||
            prev.type == _TokenType.rightParen ||
            prev.type == _TokenType.postfixOp;
        final currStartsValue = curr.type == _TokenType.number ||
            curr.type == _TokenType.leftParen ||
            curr.type == _TokenType.function;
        if (prevEndsValue && currStartsValue) {
          result.add(const _Token(_TokenType.operator, '*'));
        }
      }
      result.add(curr);
    }

    return result;
  }

  List<_Token> _toRpn(List<_Token> tokens) {
    final output = <_Token>[];
    final stack = <_Token>[];

    for (final token in tokens) {
      switch (token.type) {
        case _TokenType.number:
          output.add(token);
          break;
        case _TokenType.function:
        case _TokenType.unaryOp:
          stack.add(token);
          break;
        case _TokenType.postfixOp:
          output.add(token);
          break;
        case _TokenType.operator:
          while (stack.isNotEmpty) {
            final top = stack.last;
            if (top.type == _TokenType.function ||
                top.type == _TokenType.unaryOp ||
                (top.type == _TokenType.operator &&
                    ((_isLeftAssoc(token.value) &&
                            _precedence(token.value) <=
                                _precedence(top.value)) ||
                        (!_isLeftAssoc(token.value) &&
                            _precedence(token.value) <
                                _precedence(top.value))))) {
              output.add(stack.removeLast());
            } else {
              break;
            }
          }
          stack.add(token);
          break;
        case _TokenType.leftParen:
          stack.add(token);
          break;
        case _TokenType.rightParen:
          bool foundLeft = false;
          while (stack.isNotEmpty) {
            final top = stack.removeLast();
            if (top.type == _TokenType.leftParen) {
              foundLeft = true;
              break;
            }
            output.add(top);
          }
          if (!foundLeft) {
            throw const FormatException('Mismatched parentheses');
          }
          if (stack.isNotEmpty && stack.last.type == _TokenType.function) {
            output.add(stack.removeLast());
          }
          break;
      }
    }

    while (stack.isNotEmpty) {
      final top = stack.removeLast();
      if (top.type == _TokenType.leftParen ||
          top.type == _TokenType.rightParen) {
        throw const FormatException('Mismatched parentheses');
      }
      output.add(top);
    }
    return output;
  }

  double _evalRpn(List<_Token> rpn, {required bool isDegreeMode}) {
    final stack = <double>[];

    for (final token in rpn) {
      switch (token.type) {
        case _TokenType.number:
          stack.add(token.numberValue!);
          break;
        case _TokenType.unaryOp:
          if (stack.isEmpty) throw const FormatException('Invalid expression');
          final v = stack.removeLast();
          stack.add(-v);
          break;
        case _TokenType.postfixOp:
          if (stack.isEmpty) throw const FormatException('Invalid expression');
          final v = stack.removeLast();
          if (token.value == '%') {
            stack.add(v / 100.0);
          } else if (token.value == '!') {
            stack.add(_factorial(v));
          }
          break;
        case _TokenType.function:
          if (stack.isEmpty) throw const FormatException('Missing argument');
          final v = stack.removeLast();
          stack.add(_applyFunction(token.value, v, isDegreeMode: isDegreeMode));
          break;
        case _TokenType.operator:
          if (stack.length < 2) {
            throw const FormatException('Invalid expression');
          }
          final b = stack.removeLast();
          final a = stack.removeLast();
          switch (token.value) {
            case '+':
              stack.add(a + b);
              break;
            case '-':
              stack.add(a - b);
              break;
            case '*':
              stack.add(a * b);
              break;
            case '/':
              if (b == 0) {
                throw const FormatException('Cannot divide by zero');
              }
              stack.add(a / b);
              break;
            case '^':
              final res = math.pow(a, b).toDouble();
              if (res.isNaN || res.isInfinite) {
                throw const FormatException('Math domain error');
              }
              stack.add(res);
              break;
          }
          break;
        case _TokenType.leftParen:
        case _TokenType.rightParen:
          break;
      }
    }

    if (stack.length != 1) {
      throw const FormatException('Invalid expression');
    }
    final ans = stack.first;
    if (ans.isNaN || ans.isInfinite) {
      throw const FormatException('Result is undefined');
    }
    return ans;
  }

  double _applyFunction(String fn, double v, {required bool isDegreeMode}) {
    final rad = isDegreeMode ? v * math.pi / 180.0 : v;
    switch (fn) {
      case 'sin':
        final r = math.sin(rad);
        return r.abs() < 1e-12 ? 0.0 : r;
      case 'cos':
        final r = math.cos(rad);
        return r.abs() < 1e-12 ? 0.0 : r;
      case 'tan':
        final c = math.cos(rad);
        if (c.abs() < 1e-12) {
          throw const FormatException('Tangent undefined at 90°');
        }
        final r = math.tan(rad);
        return r.abs() < 1e-12 ? 0.0 : r;
      case 'asin':
        if (v < -1 || v > 1) {
          throw const FormatException('asin domain is [-1, 1]');
        }
        final r = math.asin(v);
        return isDegreeMode ? r * 180.0 / math.pi : r;
      case 'acos':
        if (v < -1 || v > 1) {
          throw const FormatException('acos domain is [-1, 1]');
        }
        final r = math.acos(v);
        return isDegreeMode ? r * 180.0 / math.pi : r;
      case 'atan':
        final r = math.atan(v);
        return isDegreeMode ? r * 180.0 / math.pi : r;
      case 'log':
      case 'lg':
        if (v <= 0) throw const FormatException('log requires positive input');
        return math.log(v) / math.ln10;
      case 'ln':
        if (v <= 0) throw const FormatException('ln requires positive input');
        return math.log(v);
      case 'sqrt':
        if (v < 0) {
          throw const FormatException('Square root requires non-negative input');
        }
        return math.sqrt(v);
      case 'cbrt':
        return v < 0
            ? -math.pow(-v, 1 / 3).toDouble()
            : math.pow(v, 1 / 3).toDouble();
      case 'abs':
        return v.abs();
      case 'exp':
        return math.exp(v);
      case 'floor':
        return v.floorToDouble();
      case 'ceil':
        return v.ceilToDouble();
      default:
        throw FormatException('Unsupported function: $fn');
    }
  }

  double _factorial(double n) {
    if (n < 0 || n != n.roundToDouble()) {
      throw const FormatException('Factorial requires a non-negative integer');
    }
    if (n > 170) {
      throw const FormatException('Factorial overflow (>170)');
    }
    double result = 1;
    for (int i = 2; i <= n.toInt(); i++) {
      result *= i;
    }
    return result;
  }

  int _precedence(String op) {
    switch (op) {
      case '+':
      case '-':
        return 1;
      case '*':
      case '/':
        return 2;
      case '^':
        return 3;
      default:
        return 0;
    }
  }

  bool _isLeftAssoc(String op) => op != '^';
  bool _isDigit(String ch) => ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57;
  bool _isAlpha(String ch) {
    final c = ch.codeUnitAt(0);
    return (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
  }

  static const Set<String> _supportedFunctions = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'log',
    'lg',
    'ln',
    'sqrt',
    'cbrt',
    'abs',
    'exp',
    'floor',
    'ceil',
  };
}

enum _TokenType {
  number,
  operator,
  unaryOp,
  postfixOp,
  function,
  leftParen,
  rightParen,
}

class _Token {
  final _TokenType type;
  final String value;
  final double? numberValue;

  const _Token(this.type, this.value, {this.numberValue});
}
