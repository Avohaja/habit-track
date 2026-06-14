import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';
import '../theme/app_theme.dart';

class HabitCard extends StatefulWidget {
  final Habit habit;
  final int index;
  final DateTime selectedDate;

  const HabitCard({
    super.key,
    required this.habit,
    required this.index,
    required this.selectedDate,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with SingleTickerProviderStateMixin {
  late AnimationController _checkController;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.habit.isCompletedOn(widget.selectedDate);
    final color = AppTheme.habitColors[widget.habit.colorIndex % AppTheme.habitColors.length];
    final streak = widget.habit.currentStreak;
    final last7 = widget.habit.lastSevenDays();

    return Animate(
      effects: [
        FadeEffect(delay: Duration(milliseconds: widget.index * 80), duration: 400.ms),
        SlideEffect(
          begin: const Offset(0, 0.2),
          delay: Duration(milliseconds: widget.index * 80),
          duration: 400.ms,
          curve: Curves.easeOut,
        ),
      ],
      child: GestureDetector(
        onLongPress: () => _showOptions(context),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isCompleted ? color.withOpacity(0.4) : AppTheme.divider,
              width: 1.5,
            ),
            boxShadow: isCompleted
                ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 4))]
                : [],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Emoji + color dot
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(widget.habit.emoji, style: const TextStyle(fontSize: 24)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Name + description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.habit.name,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          if (widget.habit.description != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.habit.description!,
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Check button
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        context.read<HabitsProvider>().toggleHabit(widget.habit.id, widget.selectedDate);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isCompleted ? color : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCompleted ? color : AppTheme.textSecondary,
                            width: 2,
                          ),
                          boxShadow: isCompleted
                              ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 12, spreadRadius: 1)]
                              : [],
                        ),
                        child: isCompleted
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                                .animate(key: ValueKey(isCompleted))
                                .scale(begin: const Offset(0.3, 0.3), duration: 250.ms, curve: Curves.elasticOut)
                            : const SizedBox(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Last 7 days mini-tracker
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Streak
                    Row(
                      children: [
                        Icon(Icons.local_fire_department_rounded,
                            color: streak > 0 ? const Color(0xFFFF9F43) : AppTheme.textSecondary,
                            size: 18),
                        const SizedBox(width: 4),
                        Text(
                          '$streak jour${streak != 1 ? 's' : ''}',
                          style: TextStyle(
                            color: streak > 0 ? const Color(0xFFFF9F43) : AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    // Last 7 days dots
                    Row(
                      children: List.generate(7, (i) {
                        final done = last7[i];
                        return Container(
                          margin: const EdgeInsets.only(left: 5),
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: done ? color : AppTheme.divider,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textSecondary.withOpacity(0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF6B6B)),
            title: const Text('Supprimer l\'habitude', style: TextStyle(color: Color(0xFFFF6B6B))),
            onTap: () {
              Navigator.pop(ctx);
              context.read<HabitsProvider>().deleteHabit(widget.habit.id);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
