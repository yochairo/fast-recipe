import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

class CalendarWeekStrip extends StatelessWidget {
  const CalendarWeekStrip({
    super.key,
    required this.selectedDay,
    required this.daysWithRecipes,
    required this.languageCode,
    required this.onSelectDay,
    required this.onPreviousWeek,
    required this.onNextWeek,
  });

  final DateTime selectedDay;
  final Set<DateTime> daysWithRecipes;
  final String languageCode;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;

  static const _esMonths = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const _enMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _esWeekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  static const _enWeekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isEn = languageCode == 'en';
    final monthName = (isEn ? _enMonths : _esMonths)[selectedDay.month - 1];
    final weekdays = isEn ? _enWeekdays : _esWeekdays;

    final startOfWeek = selectedDay.subtract(
      Duration(days: selectedDay.weekday - 1),
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: onPreviousWeek,
                icon: Icon(Icons.chevron_left_rounded, color: colors.text),
                visualDensity: VisualDensity.compact,
              ),
              Text(
                '$monthName ${selectedDay.year}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
              IconButton(
                onPressed: onNextWeek,
                icon: Icon(Icons.chevron_right_rounded, color: colors.text),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(7, (index) {
              final date = DateTime(
                startOfWeek.year,
                startOfWeek.month,
                startOfWeek.day + index,
              );
              final isSelected = date == selectedDay;
              final isToday = date == today;
              final hasRecipe = daysWithRecipes.contains(date);

              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelectDay(date),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    children: [
                      Text(
                        weekdays[index],
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.secondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colors.accent
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: !isSelected && isToday
                              ? Border.all(color: colors.accent, width: 1.5)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected ? Colors.white : colors.text,
                              ),
                            ),
                            if (hasRecipe)
                              Container(
                                margin: const EdgeInsets.only(top: 1),
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : colors.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
