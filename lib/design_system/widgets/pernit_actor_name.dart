import 'package:flutter/material.dart';

/// A person's name displayed under a workflow step. Long names are
/// abbreviated to "first name + second name initial…" with the full name
/// available via tooltip and semantics.
class PernitActorName extends StatelessWidget {
  final String name;
  final TextStyle? style;

  const PernitActorName({super.key, required this.name, this.style});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final text = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout(maxWidth: constraints.maxWidth);
      final needsAbbreviation = text.didExceedMaxLines;
      text.dispose();
      final names = name.split(RegExp(r'\s+'));
      final label = needsAbbreviation && names.length > 1
          ? '${names.first} ${String.fromCharCode(names[1].runes.first)}…'
          : name;
      return Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: Text(
          label,
          semanticsLabel: name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: style,
        ),
      );
    },
  );
}
