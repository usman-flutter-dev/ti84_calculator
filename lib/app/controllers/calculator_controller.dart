import 'dart:math' as dartmath;
import 'package:get/get.dart';
import 'package:math_expressions/math_expressions.dart';
import 'settings_controller.dart';

// ══════════════════════════════════════════════════════════════
//  CalculatorController
//  - All calculator logic: input, evaluation, history, modes
//  - Uses math_expressions for parsing (mathjs equivalent)
// ══════════════════════════════════════════════════════════════
class CalculatorController extends GetxController {
  final _settings = Get.find<SettingsController>();

  // ── Reactive display state ──
  final expression = ''.obs; // What user is typing
  final result = ''.obs; // Evaluated result shown below
  final errorMsg = ''.obs; // ERR: messages
  final isError = false.obs; // true = red error, false = gray hint
  final livePreview = ''.obs; // Dim live result while typing
  final is2nd = false.obs; // 2nd key active
  final isAlpha = false.obs; // Alpha key active

  // ── Internal state ──
  double _ans = 0; // ANS variable
  final List<_HistItem> _hist = []; // Calculation history
  final history = <_HistItem>[].obs; // Reactive history list
  int _cursorPos = 0; // Cursor position in expression
  int _histNav = -1; // History navigation index
  final Map<String, double> _mem = {}; // Variable memory (STO)

  // ── math_expressions parser ──
  final _parser = Parser();
  final _evaluator = RealEvaluator();
  // final _evaluator = ExpressionEvaluator();

  // ════════════════════════════════════
  //  INPUT METHODS
  // ════════════════════════════════════

  /// Insert any string at cursor position
  void insert(String ch) {
    final e = expression.value;
    expression.value =
        e.substring(0, _cursorPos) + ch + e.substring(_cursorPos);
    _cursorPos += ch.length;
    result.value = '';
    _clearError();
    _updateLivePreview();
    _settings.haptic();
  }

  /// Insert number or operator char
  void insertChar(String ch) {
    // If expression is empty and char is digit/dot, start fresh
    if (expression.value.isEmpty && RegExp(r'^[0-9.]$').hasMatch(ch)) {
      expression.value = ch;
      _cursorPos = 1;
      result.value = '';
      _clearError();
      _updateLivePreview();
      _settings.haptic();
      return;
    }
    insert(ch);
  }

  /// 2nd key: if active use [sec], else use [norm]
  void insert2nd(String sec, String norm) {
    if (is2nd.value) {
      _clear2nd();
      insert(sec);
    } else if (isAlpha.value) {
      _clearAlpha();
      insert(_alphaChar(norm) ?? norm);
    } else {
      insert(norm);
    }
  }

  /// Negative / ANS key
  void insertNeg() {
    if (is2nd.value) {
      _clear2nd();
      _histUp();
      return;
    }
    final tail = expression.value.substring(0, _cursorPos).trimRight();
    if (tail.isEmpty || RegExp(r'[+\-*/^(,]$').hasMatch(tail)) {
      insert('-');
    } else {
      insert('*(-1)');
    }
  }

  /// Backspace — delete character before cursor
  void backspace() {
    _settings.haptic();
    if (expression.value.isNotEmpty && _cursorPos > 0) {
      expression.value =
          expression.value.substring(0, _cursorPos - 1) +
          expression.value.substring(_cursorPos);
      _cursorPos = (_cursorPos - 1).clamp(0, expression.value.length);
      result.value = '';
      _clearError();
      _updateLivePreview();
    }
  }

  /// ENTER — evaluate expression
  void pressEnter() {
    _settings.haptic(heavy: true);

    if (expression.value.trim().isEmpty) {
      // Re-run last history item
      if (_hist.isNotEmpty) {
        final last = _hist.last;
        expression.value = last.expr;
        _cursorPos = expression.value.length;
        result.value = last.result;
        _clearError();
      }
      return;
    }

    try {
      final r = _evaluate(expression.value);
      _ans = r is double ? r : 0;
      result.value = _fmt(r);
      livePreview.value = '';
      _clearError();

      final item = _HistItem(expr: expression.value, result: result.value);
      _hist.add(item);
      if (_hist.length > 100) _hist.removeAt(0);
      history.assignAll(_hist.reversed.take(5).toList().reversed.toList());
      _histNav = -1;
    } catch (e) {
      result.value = '';
      livePreview.value = '';
      _setError(_fmtError(e.toString()), isError: true);
    }
  }

  /// CLEAR key
  void pressClear() {
    _settings.haptic();
    if (expression.value.isNotEmpty) {
      expression.value = '';
      _cursorPos = 0;
      result.value = '';
      livePreview.value = '';
      _clearError();
    } else {
      _hist.clear();
      history.clear();
      _setError('Memory cleared', isError: false);
    }
  }

  /// MODE key — toggle degree/radian or clear if 2nd
  void pressMode() {
    _settings.haptic();
    if (is2nd.value) {
      _clear2nd();
      expression.value = '';
      _cursorPos = 0;
      result.value = '';
      livePreview.value = '';
      _clearError();
    } else {
      _settings.toggleDegrees();
      _setError(
        _settings.isDegrees.value ? 'DEGREE MODE' : 'RADIAN MODE',
        isError: false,
      );
    }
  }

  /// STO key — store ANS to memory
  void pressSto() {
    _settings.haptic();
    if (is2nd.value) {
      _clear2nd();
      insert(_fmt(_ans)); // RCL = insert ANS value
    } else {
      _mem['ANS'] = _ans;
      _setError('Stored: ${_fmt(_ans)}', isError: false);
    }
  }

  /// Feature key — shows "coming soon" hint
  void pressFeature(String name) {
    _settings.haptic();
    _setError('$name — coming soon', isError: false);
  }

  // ── 2nd / Alpha toggles ──
  void toggle2nd() {
    is2nd.value = !is2nd.value;
    if (is2nd.value) isAlpha.value = false;
    _settings.haptic();
  }

  void toggleAlpha() {
    isAlpha.value = !isAlpha.value;
    if (isAlpha.value) is2nd.value = false;
    _settings.haptic();
  }

  void _clear2nd() {
    is2nd.value = false;
  }

  void _clearAlpha() {
    isAlpha.value = false;
  }

  // ── Cursor navigation ──
  void cursorLeft() {
    _cursorPos = (_cursorPos - 1).clamp(0, expression.value.length);
    _settings.haptic();
  }

  void cursorRight() {
    _cursorPos = (_cursorPos + 1).clamp(0, expression.value.length);
    _settings.haptic();
  }

  void _histUp() {
    if (_hist.isEmpty) return;
    _histNav = (_histNav + 1).clamp(0, _hist.length - 1);
    final item = _hist[_hist.length - 1 - _histNav];
    expression.value = item.expr;
    _cursorPos = expression.value.length;
    result.value = item.result;
    _clearError();
    _settings.haptic();
  }

  void histDown() {
    _settings.haptic();
    if (_histNav > 0) {
      _histNav--;
      final item = _hist[_hist.length - 1 - _histNav];
      expression.value = item.expr;
      _cursorPos = expression.value.length;
      result.value = item.result;
    } else {
      _histNav = -1;
      expression.value = '';
      _cursorPos = 0;
      result.value = '';
    }
    _clearError();
  }

  // ════════════════════════════════════
  //  MATH ENGINE
  //  Uses math_expressions package
  // ════════════════════════════════════

  dynamic _evaluate(String raw) {
    String e = raw.trim();

    // ── Normalise operators ──
    e = e.replaceAll('×', '*');
    e = e.replaceAll('÷', '/');
    e = e.replaceAll('−', '-');
    e = e.replaceAll('x²', '^2');
    e = e.replaceAll('x⁻¹', '^(-1)');
    e = e.replaceAll('ans', _fmt(_ans));
    e = e.replaceAll('√(', 'sqrt(');
    e = e.replaceAll('π', '${dartmath.pi}');
    e = e.replaceAll('e^(', 'exp(');
    e = e.replaceAll('log(', 'log10('); // ✅ TI-84: log = base 10

    // ── Degree/Radian trig substitution ──
    if (_settings.isDegrees.value) {
      e = _wrapTrig(e);
    }

    // ── Parse and evaluate ──
    try {
      final Expression expr = _parser.parse(e);
      // final ContextModel cm = ContextModel(); // ✅ Required
      final double val = _evaluator.evaluate(expr).toDouble(); // ✅
      if (val.isNaN) throw Exception('ERR:DOMAIN');
      if (val.isInfinite) throw Exception('ERR:DIVIDE BY 0');
      return val;
    } catch (ex) {
      rethrow;
    }
  }

  /// Wraps sin/cos/tan arguments with degree-to-radian conversion.
  /// sin(30) → sin(30*0.017453292519943295)

  String _wrapTrig(String e) {
    final rad = (dartmath.pi / 180).toString();

    // ❌ Yeh line hatao — kuch nahi karti:
    // e = e.replaceAllMapped(RegExp(r'a(sin|cos|tan)\('), (m) => 'a${m[1]}(');

    //   // sin/cos/tan — multiply arg by deg conversion inside
    //   // We do a token-level replacement: sin( → sin(degToRad*(
    //   // Since math_expressions doesn't support custom functions directly,
    //   // we convert: sin(expr) → sin(expr * rad)
    //   // Simplest reliable approach: replace "sin(" etc. and add *rad before closing
    //   // For nested expressions this needs full parsing — we use a safe regex for common patterns

    e = _replaceTrigDeg(e, 'sin', rad);
    e = _replaceTrigDeg(e, 'cos', rad);
    e = _replaceTrigDeg(e, 'tan', rad);

    return e;
  }

  /// Replaces fn(content) → fn(content * rad) using bracket matching
  String _replaceTrigDeg(String e, String fn, String rad) {
    final result = StringBuffer();
    int i = 0;
    while (i < e.length) {
      // Check if we're at a trig function that is NOT preceded by 'a'
      if (i < e.length - fn.length &&
          e.substring(i, i + fn.length) == fn &&
          e[i + fn.length] == '(' &&
          (i == 0 || e[i - 1] != 'a')) {
        // Found fn(
        result.write(fn);
        result.write('(');
        i += fn.length + 1;

        // Find matching closing paren
        int depth = 1;
        final inner = StringBuffer();
        while (i < e.length && depth > 0) {
          if (e[i] == '(') depth++;
          if (e[i] == ')') depth--;
          if (depth > 0) inner.write(e[i]);
          i++;
        }
        // Write: fn(inner * rad)
        result.write('(${inner.toString()})*$rad');
        result.write(')');
      } else {
        result.write(e[i]);
        i++;
      }
    }
    return result.toString();
  }

  // ════════════════════════════════════
  //  FORMATTING
  // ════════════════════════════════════

  String _fmt(dynamic n) {
    if (n is! double && n is! int) return n.toString();
    final d = (n as num).toDouble();
    if (!d.isFinite) return d > 0 ? '1E99' : '-1E99';
    if (d == 0) return '0';
    if (d == d.roundToDouble() && d.abs() < 1e10) return d.toInt().toString();
    if (d.abs() >= 1e10 || (d.abs() < 1e-4 && d != 0)) {
      return d
          .toStringAsExponential(8)
          .replaceAll('e+', 'E')
          .replaceAll('e-', 'E-')
          .replaceAll('e', 'E');
    }
    return double.parse(d.toStringAsPrecision(10)).toString();
  }

  String _fmtError(String msg) {
    final m = msg.toLowerCase();
    if (m.contains('divide') || m.contains('zero')) return 'ERR:DIVIDE BY 0';
    if (m.contains('domain') || m.contains('nan')) return 'ERR:DOMAIN';
    if (m.contains('syntax') || m.contains('unexpected')) return 'ERR:SYNTAX';
    if (m.contains('undefined') || m.contains('not def')) {
      return 'ERR:UNDEFINED';
    }
    if (m.contains('overflow')) return 'ERR:OVERFLOW';
    return 'ERR:SYNTAX';
  }

  // ── Live preview while typing ──
  void _updateLivePreview() {
    if (expression.value.isEmpty) {
      livePreview.value = '';
      return;
    }
    try {
      final r = _evaluate(expression.value);
      livePreview.value = _fmt(r);
    } catch (_) {
      livePreview.value = '';
    }
  }

  // ── Error helpers ──
  void _clearError() {
    errorMsg.value = '';
    isError.value = false;
  }

  void _setError(String msg, {required bool isError}) {
    errorMsg.value = msg;
    this.isError.value = isError;
    if (!isError) {
      // Auto-clear hint messages after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (errorMsg.value == msg) _clearError();
      });
    }
  }

  // ── Alpha key letter map ──
  static String? _alphaChar(String norm) {
    const map = {
      'sin(': 'F',
      'cos(': 'G',
      'tan(': 'H',
      '^': 'I',
      'x^2': 'J',
      ',': 'K',
      '(': 'L',
      ')': 'M',
      '/': 'N',
      'log(': 'O',
      '7': 'u',
      '8': 'v',
      '9': 'w',
      'ln(': 'T',
      '4': 'U',
      '5': 'V',
      '6': 'W',
      '-': 'X',
      '1': 'Y',
      '2': 'Z',
      '.': 'i',
    };
    return map[norm];
  }
}

/// Simple history item model
class _HistItem {
  final String expr;
  final String result;
  const _HistItem({required this.expr, required this.result});
}
