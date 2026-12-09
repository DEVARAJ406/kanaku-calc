import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/utilities/formatters.dart';
import '../../data/database/db_helper.dart';
import '../../localization/app_localizations.dart';
import '../../models/app_models.dart';
import '../../services/calculation_engine/calculation_engine.dart';

class NormalScientificCalculatorScreen extends StatefulWidget {
  final AppSettingsState settings;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const NormalScientificCalculatorScreen({
    super.key,
    required this.settings,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<NormalScientificCalculatorScreen> createState() =>
      _NormalScientificCalculatorScreenState();
}

class _NormalScientificCalculatorScreenState
    extends State<NormalScientificCalculatorScreen> {
  final _evaluator = CalculationEngine.instance.expression;
  String _expression = '';
  String _livePreview = '';
  String _error = '';
  bool _isScientific = false;
  bool _isDegreeMode = true;
  double _memory = 0;
  final List<(String expr, String res)> _sessionHistory = [];

  void _feedback() {
    if (widget.settings.hapticEnabled) {
      HapticFeedback.lightImpact();
    }
    if (widget.settings.soundEnabled) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  void _append(String text) {
    _feedback();
    setState(() {
      _error = '';
      _expression += text;
      _updateLivePreview();
    });
  }

  void _clear() {
    _feedback();
    setState(() {
      _expression = '';
      _livePreview = '';
      _error = '';
    });
  }

  void _backspace() {
    _feedback();
    if (_expression.isEmpty) return;
    setState(() {
      _error = '';
      _expression = _expression.substring(0, _expression.length - 1);
      _updateLivePreview();
    });
  }

  void _toggleSign() {
    _feedback();
    if (_expression.isEmpty) {
      _append('-');
      return;
    }
    setState(() {
      if (_expression.startsWith('-')) {
        _expression = _expression.substring(1);
      } else {
        _expression = '-($_expression)';
      }
      _updateLivePreview();
    });
  }

  void _updateLivePreview() {
    if (_expression.isEmpty) {
      _livePreview = '';
      return;
    }
    try {
      final val = _evaluator.evaluate(
        _expression,
        isDegreeMode: _isDegreeMode,
      );
      _livePreview = AppFormatters.formatDisplayResult(val);
    } catch (_) {
      _livePreview = '';
    }
  }

  Future<void> _evaluateEquals() async {
    _feedback();
    if (_expression.trim().isEmpty) return;
    try {
      final val = _evaluator.evaluate(
        _expression,
        isDegreeMode: _isDegreeMode,
      );
      final formatted = AppFormatters.formatDisplayResult(val);
      final exprCopy = _expression;
      setState(() {
        _sessionHistory.insert(0, (exprCopy, formatted));
        _expression = formatted;
        _livePreview = '';
        _error = '';
      });
      await DbHelper.instance.insertHistory(
        CalculationHistoryItem(
          calcId: 'normal',
          title: _isScientific ? 'Scientific Calculator' : 'Normal Calculator',
          category: 'basic',
          inputSummary: exprCopy,
          resultSummary: formatted,
          primaryValue: val,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    } on FormatException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Invalid expression');
    }
  }

  void _memoryAction(String action) {
    _feedback();
    double currentVal = 0;
    try {
      if (_expression.isNotEmpty) {
        currentVal =
            _evaluator.evaluate(_expression, isDegreeMode: _isDegreeMode);
      }
    } catch (_) {}

    setState(() {
      switch (action) {
        case 'MC':
          _memory = 0;
          break;
        case 'M+':
          _memory += currentVal;
          break;
        case 'M-':
          _memory -= currentVal;
          break;
        case 'MR':
          _expression += AppFormatters.formatDisplayResult(_memory);
          _updateLivePreview();
          break;
      }
    });
  }

  void _showHistorySheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: _sessionHistory.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No calculations in this session yet')),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _sessionHistory.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final (expr, res) = _sessionHistory[i];
                  return ListTile(
                    title: Text(expr,
                        style: Theme.of(context).textTheme.bodyMedium),
                    subtitle: Text('= $res',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    trailing: const Icon(Icons.input_rounded),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _expression = res;
                        _updateLivePreview();
                      });
                    },
                  );
                },
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.t('calc_normal'),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ActionChip(
              avatar: Icon(
                _isScientific ? Icons.science : Icons.science_outlined,
                size: 16,
              ),
              label: Text(
                _isScientific ? 'SCI' : 'BASIC',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              visualDensity: VisualDensity.compact,
              onPressed: () {
                _feedback();
                setState(() => _isScientific = !_isScientific);
              },
            ),
          ),
          IconButton(
            tooltip: 'Session History',
            icon: const Icon(Icons.history_rounded),
            onPressed: _showHistorySheet,
          ),
          IconButton(
            icon: Icon(
              widget.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_border_rounded,
              color: widget.isFavorite ? Colors.amber : null,
            ),
            onPressed: widget.onToggleFavorite,
          ),
          PopupMenuButton<String>(
            onSelected: (val) {
              final text = _livePreview.isNotEmpty ? _livePreview : _expression;
              if (val == 'copy' && text.isNotEmpty) {
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')),
                );
              } else if (val == 'share' && _expression.isNotEmpty) {
                Share.share('Kanaku Calc: $_expression'
                    '${_livePreview.isNotEmpty ? ' = $_livePreview' : ''}');
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'copy', child: Text('Copy Result')),
              PopupMenuItem(value: 'share', child: Text(loc.t('share'))),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Display Panel (No intrusive ads in Normal Calculator per PDF)
            Expanded(
              flex: _isScientific ? 3 : 4,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_memory != 0)
                          Chip(
                            label: Text(
                              'M = ${AppFormatters.formatDisplayResult(_memory)}',
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                            visualDensity: VisualDensity.compact,
                          )
                        else
                          const SizedBox.shrink(),
                        if (_isScientific)
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(value: true, label: Text('DEG')),
                              ButtonSegment(value: false, label: Text('RAD')),
                            ],
                            selected: {_isDegreeMode},
                            onSelectionChanged: (v) {
                              setState(() {
                                _isDegreeMode = v.first;
                                _updateLivePreview();
                              });
                            },
                          ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: SelectableText(
                            _expression.isEmpty ? '0' : _expression,
                            style: TextStyle(
                              fontSize: _expression.length > 16 ? 28 : 38,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_error.isNotEmpty)
                          Text(
                            _error,
                            style: TextStyle(
                              color: cs.error,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (_livePreview.isNotEmpty)
                          Text(
                            '= $_livePreview',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: cs.primary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Memory bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: ['MC', 'M+', 'M-', 'MR']
                    .map(
                      (m) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: OutlinedButton(
                            onPressed: () => _memoryAction(m),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(m,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 12)),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 6),

            // Scientific keypad drawer
            if (_isScientific)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    _sciRow([
                      ('sin', 'sin('),
                      ('cos', 'cos('),
                      ('tan', 'tan('),
                      ('log', 'log('),
                      ('ln', 'ln('),
                    ]),
                    const SizedBox(height: 6),
                    _sciRow([
                      ('asin', 'asin('),
                      ('acos', 'acos('),
                      ('atan', 'atan('),
                      ('√', 'sqrt('),
                      ('x!', '!'),
                    ]),
                    const SizedBox(height: 6),
                    _sciRow([
                      ('π', 'π'),
                      ('e', 'e'),
                      ('x²', '^2'),
                      ('x^y', '^'),
                      ('1/x', '^(-1)'),
                    ]),
                    const SizedBox(height: 8),
                  ],
                ),
              ),

            // Main Keypad
            Expanded(
              flex: 6,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Column(
                  children: [
                    _padRow(context, isDark, [
                      _BtnSpec('C', onTap: _clear, isDestructive: true),
                      _BtnSpec('( )', onTap: _insertSmartParen, isOp: true),
                      _BtnSpec('%', onTap: () => _append('%'), isOp: true),
                      _BtnSpec('÷', onTap: () => _append('÷'), isOp: true),
                    ]),
                    _padRow(context, isDark, [
                      _BtnSpec('7', onTap: () => _append('7')),
                      _BtnSpec('8', onTap: () => _append('8')),
                      _BtnSpec('9', onTap: () => _append('9')),
                      _BtnSpec('×', onTap: () => _append('×'), isOp: true),
                    ]),
                    _padRow(context, isDark, [
                      _BtnSpec('4', onTap: () => _append('4')),
                      _BtnSpec('5', onTap: () => _append('5')),
                      _BtnSpec('6', onTap: () => _append('6')),
                      _BtnSpec('−', onTap: () => _append('−'), isOp: true),
                    ]),
                    _padRow(context, isDark, [
                      _BtnSpec('1', onTap: () => _append('1')),
                      _BtnSpec('2', onTap: () => _append('2')),
                      _BtnSpec('3', onTap: () => _append('3')),
                      _BtnSpec('+', onTap: () => _append('+'), isOp: true),
                    ]),
                    _padRow(context, isDark, [
                      _BtnSpec('+/-', onTap: _toggleSign),
                      _BtnSpec('0', onTap: () => _append('0')),
                      _BtnSpec('.', onTap: () => _append('.')),
                      _BtnSpec('⌫', onTap: _backspace, isOp: true),
                    ]),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _evaluateEquals,
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text('=', style: TextStyle(fontSize: 26)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _insertSmartParen() {
    final opens = '('.allMatches(_expression).length;
    final closes = ')'.allMatches(_expression).length;
    if (opens > closes &&
        _expression.isNotEmpty &&
        RegExp(r'[0-9πe)!]$').hasMatch(_expression)) {
      _append(')');
    } else {
      _append('(');
    }
  }

  Widget _sciRow(List<(String label, String token)> items) {
    return Row(
      children: items
          .map(
            (e) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FilledButton.tonal(
                  onPressed: () => _append(e.$2),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    e.$1,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _padRow(BuildContext context, bool isDark, List<_BtnSpec> buttons) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Row(
        children: buttons.map((b) {
          Color bg = isDark ? const Color(0xFF1A2232) : Colors.white;
          Color fg = isDark ? Colors.white : const Color(0xFF0F172A);
          if (b.isDestructive) {
            bg = cs.error.withOpacity(0.15);
            fg = cs.error;
          } else if (b.isOp) {
            bg = cs.primary.withOpacity(0.14);
            fg = cs.primary;
          }

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Material(
                color: bg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: b.onTap,
                  child: Center(
                    child: Text(
                      b.label,
                      style: TextStyle(
                        fontSize: b.label.length > 2 ? 17 : 22,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BtnSpec {
  final String label;
  final VoidCallback onTap;
  final bool isOp;
  final bool isDestructive;

  _BtnSpec(
    this.label, {
    required this.onTap,
    this.isOp = false,
    this.isDestructive = false,
  });
}
