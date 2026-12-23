import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';

const _keywords = {
  'False', 'None', 'True', 'and', 'as', 'break', 'class', 'continue', 'def',
  'elif', 'else', 'except', 'finally', 'for', 'from', 'if', 'import', 'in',
  'is', 'lambda', 'not', 'or', 'pass', 'raise', 'return', 'try', 'while',
  'with', 'yield',
};
const _builtins = {
  'print', 'input', 'int', 'float', 'str', 'bool', 'len', 'range', 'type',
  'list', 'dict', 'set', 'tuple', 'sum', 'min', 'max', 'sorted', 'open',
  'enumerate', 'zip', 'round', 'abs', 'super', 'self',
};

final _token = RegExp(
  r'''(#[^\n]*)|([fFrR]?"(?:\\.|[^"\\\n])*"|[fFrR]?'(?:\\.|[^'\\\n])*')|(\b\d+(?:\.\d+)?\b)|(@\w+(?:\.\w+)?)|(\b[A-Za-z_]\w*\b)''',
);

/// Python source as coloured spans (comments, strings, numbers, keywords, built-ins).
TextSpan highlightPython(String code, TextStyle base) {
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in _token.allMatches(code)) {
    if (m.start > last) spans.add(TextSpan(text: code.substring(last, m.start)));
    final s = m[0]!;
    Color? col;
    if (m[1] != null) {
      col = C.faint;
    } else if (m[2] != null) {
      col = C.green;
    } else if (m[3] != null) {
      col = C.amber;
    } else if (m[4] != null) {
      col = C.pink;
    } else if (_keywords.contains(s)) {
      col = C.violet;
    } else if (_builtins.contains(s)) {
      col = C.cyan;
    }
    spans.add(TextSpan(text: s, style: col == null ? null : TextStyle(color: col)));
    last = m.end;
  }
  if (last < code.length) spans.add(TextSpan(text: code.substring(last)));
  return TextSpan(style: base, children: spans);
}

/// A code panel with optional output panel underneath. Long lines scroll sideways.
class CodeBlock extends StatelessWidget {
  final String code;
  final String? output;
  final String label;
  final Color accent;
  const CodeBlock({
    super.key,
    required this.code,
    this.output,
    this.label = 'CODE',
    this.accent = C.teal,
  });

  @override
  Widget build(BuildContext context) {
    final base = mono(13, color: C.text, h: 1.45);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: C.panel2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(border: Border(left: BorderSide(color: accent, width: 3))),
            padding: const EdgeInsets.fromLTRB(12, 6, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(label, style: mono(10, color: C.dim, w: FontWeight.w800)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Copy code',
                      visualDensity: VisualDensity.compact,
                      iconSize: 16,
                      color: C.dim,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: code));
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                          const SnackBar(content: Text('Code copied'), duration: Duration(seconds: 1)),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded),
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SelectableText.rich(highlightPython(code, base)),
                ),
              ],
            ),
          ),
          if (output != null && output!.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: C.amber.withOpacity(.06),
                border: const Border(left: BorderSide(color: C.amber, width: 3)),
              ),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('OUTPUT', style: mono(10, color: C.dim, w: FontWeight.w800)),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      output!,
                      style: mono(13, color: output!.contains('Error:') ? C.red : C.text, h: 1.45),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
