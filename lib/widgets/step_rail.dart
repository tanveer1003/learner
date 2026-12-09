import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

/// Step list like the reference videos: done = green check, active = filled cyan, rest = dim.
class StepRail extends StatelessWidget {
  final Lesson lesson;
  final int active;
  final double progress; // 0..1 within active step
  final ValueChanged<int> onTap;
  const StepRail({
    super.key,
    required this.lesson,
    required this.active,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < lesson.steps.length; i++) ...[
          _item(i),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _item(int i) {
    final s = lesson.steps[i];
    final isActive = i == active;
    final done = i < active;
    final col = lesson.accent;
    return GestureDetector(
      onTap: () => onTap(i),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? col : C.panel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isActive ? col : C.line),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: col.withOpacity(.45),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                ]
              : const [],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? C.green : (isActive ? Colors.black : C.panel2),
              ),
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: Colors.black,
                    )
                  : Text(
                      '${i + 1}',
                      style: mono(
                        11,
                        color: isActive ? Colors.white : C.dim,
                        w: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sans(
                      13.5,
                      color: isActive ? Colors.black : (done ? C.text : C.dim),
                      w: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      s.sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: dirOf(s.sub),
                      style: gloss(
                        s.sub,
                        mono(
                          isArabicScript(s.sub) ? 11 : 10,
                          color: isActive
                              ? Colors.black.withOpacity(.65)
                              : C.faint,
                        ),
                      ),
                    ),
                  ),
                  if (isActive) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 3,
                        backgroundColor: Colors.black.withOpacity(.18),
                        valueColor: const AlwaysStoppedAnimation(Colors.black),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
