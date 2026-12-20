import 'dart:async';

import 'package:flutter/material.dart';

import '../tokens/pernit_colors.dart';
import '../tokens/pernit_font_weights.dart';
export '../utils/feedback_helpers.dart';

enum PernitFeedbackTone { info, success, warning, error }

class PernitFeedback {
  PernitFeedback._();

  static OverlayEntry? _activeEntry;

  static void show(
    BuildContext context, {
    required String message,
    PernitFeedbackTone tone = PernitFeedbackTone.info,
    Duration duration = const Duration(milliseconds: 3600),
  }) {
    _activeEntry?.remove();
    _activeEntry = null;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: PernitColors.textInk,
              fontWeight: PernitFontWeights.bold,
            ),
          ),
          backgroundColor: PernitColors.surface,
          behavior: SnackBarBehavior.floating,
          elevation: 8,
        ),
      );
      return;
    }

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _PernitFeedbackOverlay(
        message: message,
        tone: tone,
        duration: duration,
        onDismissed: () {
          if (_activeEntry == entry) {
            _activeEntry = null;
          }
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void info(BuildContext context, String message) {
    show(context, message: message);
  }

  static void success(BuildContext context, String message) {
    show(context, message: message, tone: PernitFeedbackTone.success);
  }

  static void warning(BuildContext context, String message) {
    show(context, message: message, tone: PernitFeedbackTone.warning);
  }

  static void error(BuildContext context, String message) {
    final lines = message.split('\n').length;
    show(
      context,
      message: message,
      tone: PernitFeedbackTone.error,
      duration: Duration(seconds: (5 + lines * 2).clamp(7, 25).toInt()),
    );
  }
}

class _PernitFeedbackOverlay extends StatefulWidget {
  final String message;
  final PernitFeedbackTone tone;
  final Duration duration;
  final VoidCallback onDismissed;

  const _PernitFeedbackOverlay({
    required this.message,
    required this.tone,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_PernitFeedbackOverlay> createState() => _PernitFeedbackOverlayState();
}

class _PernitFeedbackOverlayState extends State<_PernitFeedbackOverlay> {
  static const _animationDuration = Duration(milliseconds: 220);

  Timer? _timer;
  var _visible = false;
  var _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
    _timer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _dismiss() {
    if (_closing || !mounted) {
      return;
    }
    setState(() {
      _closing = true;
      _visible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 12;
    final palette = _paletteFor(widget.tone);

    return PositionedDirectional(
      top: top,
      start: 16,
      end: 16,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, -0.18),
        duration: _animationDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: _animationDuration,
          curve: Curves.easeOutCubic,
          onEnd: () {
            if (_closing) {
              widget.onDismissed();
            }
          },
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: _PernitFeedbackCard(
                message: widget.message,
                palette: palette,
                icon: _iconFor(widget.tone),
                onDismissed: _dismiss,
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(PernitFeedbackTone tone) {
    return switch (tone) {
      PernitFeedbackTone.info => Icons.info_outline_rounded,
      PernitFeedbackTone.success => Icons.check_circle_outline_rounded,
      PernitFeedbackTone.warning => Icons.warning_amber_rounded,
      PernitFeedbackTone.error => Icons.error_outline_rounded,
    };
  }
}

class _PernitFeedbackCard extends StatelessWidget {
  final String message;
  final _PernitFeedbackPalette palette;
  final IconData icon;
  final VoidCallback onDismissed;

  const _PernitFeedbackCard({
    required this.message,
    required this.palette,
    required this.icon,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: message,
      child: Material(
        color: PernitColors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: palette.border),
            boxShadow: const [
              BoxShadow(
                color: PernitColors.shadowSoft,
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
              BoxShadow(
                color: PernitColors.shadowMuted,
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(color: palette.accent),
                    child: const SizedBox(width: 4),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        12,
                        12,
                        8,
                        12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FeedbackIcon(icon: icon, palette: palette),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              message,
                              maxLines: message.contains("\n") ? 12 : 6,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: PernitColors.textInk,
                                    height: 1.35,
                                    fontWeight: PernitFontWeights.bold,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                              width: 34,
                              height: 34,
                            ),
                            onPressed: onDismissed,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: PernitColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackIcon extends StatelessWidget {
  final IconData icon;
  final _PernitFeedbackPalette palette;

  const _FeedbackIcon({required this.icon, required this.palette});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.iconBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox.square(
        dimension: 34,
        child: Icon(icon, color: palette.icon, size: 20),
      ),
    );
  }
}

class _PernitFeedbackPalette {
  final Color background;
  final Color border;
  final Color accent;
  final Color iconBackground;
  final Color icon;

  const _PernitFeedbackPalette({
    required this.background,
    required this.border,
    required this.accent,
    required this.iconBackground,
    required this.icon,
  });
}

_PernitFeedbackPalette _paletteFor(PernitFeedbackTone tone) {
  Color solidSurface(Color overlay) {
    return Color.alphaBlend(overlay, PernitColors.surface);
  }

  return switch (tone) {
    PernitFeedbackTone.info => _PernitFeedbackPalette(
      background: PernitColors.surface,
      border: PernitColors.textInk.withValues(alpha: 0.14),
      accent: PernitColors.textInk,
      iconBackground: PernitColors.textInk,
      icon: PernitColors.textInverse,
    ),
    PernitFeedbackTone.success => _PernitFeedbackPalette(
      background: solidSurface(PernitColors.success.withValues(alpha: 0.14)),
      border: PernitColors.success.withValues(alpha: 0.42),
      accent: PernitColors.success,
      iconBackground: PernitColors.success.withValues(alpha: 0.18),
      icon: PernitColors.success,
    ),
    PernitFeedbackTone.warning => _PernitFeedbackPalette(
      background: PernitColors.warningSurface,
      border: PernitColors.warningBorder,
      accent: PernitColors.warning,
      iconBackground: PernitColors.warning.withValues(alpha: 0.16),
      icon: PernitColors.textInk,
    ),
    PernitFeedbackTone.error => _PernitFeedbackPalette(
      background: solidSurface(PernitColors.danger.withValues(alpha: 0.14)),
      border: PernitColors.danger.withValues(alpha: 0.42),
      accent: PernitColors.danger,
      iconBackground: PernitColors.danger.withValues(alpha: 0.18),
      icon: PernitColors.danger,
    ),
  };
}
