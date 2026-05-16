import 'package:flutter/material.dart';

import '../models/mood.dart';
import '../theme/app_theme.dart';

class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  final Mood? selected;
  final void Function(Mood) onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact)
          const Text(
            '今天心情如何？',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        if (!compact) const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: Mood.values.map((mood) {
            final isSelected = selected == mood;
            final size = isSelected ? (compact ? 52.0 : 64.0) : (compact ? 40.0 : 48.0);
            return GestureDetector(
              onTap: () => onChanged(mood),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.moodColor(mood).withAlpha(40)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: AppTheme.moodColor(mood), width: 2.5)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(mood.emoji, style: TextStyle(fontSize: compact ? 22 : 28)),
                    if (isSelected)
                      Text(
                        mood.label,
                        style: TextStyle(
                          fontSize: compact ? 9 : 10,
                          color: AppTheme.moodColor(mood),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
