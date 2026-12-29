import 'package:flutter/material.dart';
import '../tokens/pernit_colors.dart';
import 'pernit_actor_name.dart';

class PernitProgressStepper extends StatelessWidget {
  final List<PernitStepInfo> steps;
  final List<PernitStepState> states;
  final int activeIndex;
  const PernitProgressStepper({
    super.key,
    required this.steps,
    required this.states,
    required this.activeIndex,
  });
  @override
  Widget build(BuildContext context) {
    assert(steps.length > 1 && steps.length == states.length);
    final isRejected = states.contains(PernitStepState.rejected);
    return LayoutBuilder(
      builder: (context, constraints) {
        final lastStepIndex = steps.length - 1;
        final hasHistory = steps.any(
          (s) => s.actorLabel != null || s.time.isNotEmpty,
        );
        final minWidth = steps.length * (hasHistory ? 89.0 : 62.0);
        final contentWidth = constraints.maxWidth < minWidth
            ? minWidth
            : constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context);
        final labelHeight = scale.scale(10) * 1.5;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: contentWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    left: contentWidth / (2 * steps.length),
                    right: contentWidth / (2 * steps.length),
                    top: labelHeight + 22,
                    child: Row(
                      children: [
                        if (activeIndex > 0)
                          Expanded(
                            flex: activeIndex.clamp(1, lastStepIndex),
                            child: Container(
                              height: 2,
                              color: isRejected
                                  ? PernitColors.danger
                                  : PernitColors.success,
                            ),
                          ),
                        if (activeIndex < lastStepIndex)
                          Expanded(
                            flex:
                                lastStepIndex -
                                activeIndex.clamp(0, lastStepIndex - 1),
                            child: Container(
                              height: 2,
                              color: isRejected
                                  ? PernitColors.danger
                                  : PernitColors.borderMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var index = 0; index < steps.length; index += 1)
                        Expanded(
                          child: _StepperStep(
                            info: steps[index],
                            state: states[index],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StepperStep extends StatelessWidget {
  final PernitStepInfo info;
  final PernitStepState state;

  const _StepperStep({required this.info, required this.state});

  @override
  Widget build(BuildContext context) {
    final isGreen =
        state == PernitStepState.completed ||
        state == PernitStepState.activeGreen;
    final isRed = state == PernitStepState.rejected;
    final circleFill = state == PernitStepState.completed
        ? PernitColors.success
        : isRed
        ? PernitColors.danger
        : PernitColors.surface;
    final borderColor = isGreen
        ? PernitColors.success
        : isRed
        ? PernitColors.danger
        : PernitColors.borderMuted;
    final textColor = isRed
        ? PernitColors.textMuted
        : isGreen
        ? PernitColors.success
        : PernitColors.textSubtle;
    final iconColor = state == PernitStepState.completed
        ? PernitColors.textInverse
        : isRed
        ? PernitColors.textInverse
        : borderColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          info.label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            height: 15 / 10,
            fontWeight: state == PernitStepState.future
                ? FontWeight.w600
                : FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: circleFill,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2),
            boxShadow: [
              const BoxShadow(color: PernitColors.surface, spreadRadius: 4),
              if (state == PernitStepState.activeGreen)
                const BoxShadow(
                  color: PernitColors.shadowSoft,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
            ],
          ),
          child: Icon(info.icon, size: 18, color: iconColor),
        ),
        const SizedBox(height: 3),
        Text(
          info.detail,
          maxLines: 1,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 9,
            height: 12.5 / 9,
            fontWeight: state == PernitStepState.activeGreen
                ? FontWeight.w700
                : FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        if (info.actorLabel != null)
          PernitActorName(
            name: info.actorLabel!,
            style: const TextStyle(
              color: PernitColors.textSubtle,
              fontSize: 8,
              height: 9 / 8,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (info.time.isNotEmpty)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              info.time,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PernitColors.textSubtle,
                fontSize: 8,
                height: 9 / 8,
                fontWeight: FontWeight.w500,
                letterSpacing: 0,
              ),
            ),
          ),
      ],
    );
  }
}

class PernitStepInfo {
  final String label;
  final IconData icon;
  final String detail;
  final String time;
  final String? actorLabel;

  const PernitStepInfo({
    required this.label,
    required this.icon,
    required this.detail,
    this.time = '',
    this.actorLabel,
  });
}

enum PernitStepState { completed, activeGreen, future, rejected }
