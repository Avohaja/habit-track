import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/habits_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';
import '../widgets/add_habit_sheet.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.week;

  @override
  Widget build(BuildContext context) {
    final dayName = DateFormat('EEEE', 'fr').format(_selectedDay);
    final dateStr = DateFormat('d MMMM', 'fr').format(_selectedDay);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Consumer<HabitsProvider>(
          builder: (context, provider, _) {
            final rate = provider.completionRateOn(_selectedDay);
            final completed = provider.totalCompletionsOn(_selectedDay);
            final total = provider.habits.length;

            return CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      children: [
                        // Top bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  dayName.substring(0, 1).toUpperCase() + dayName.substring(1),
                                  style: Theme.of(context).textTheme.displayLarge,
                                ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1),
                                Text(
                                  dateStr,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ).animate().fadeIn(delay: 100.ms, duration: 500.ms),
                              ],
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const StatsScreen()),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardBg,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppTheme.divider),
                                ),
                                child: const Icon(Icons.bar_chart_rounded,
                                    color: AppTheme.textPrimary, size: 22),
                              ),
                            ).animate().fadeIn(delay: 150.ms),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Calendar
                        Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.divider),
                          ),
                          child: TableCalendar(
                            locale: 'fr_FR',
                            firstDay: DateTime.now().subtract(const Duration(days: 365)),
                            lastDay: DateTime.now().add(const Duration(days: 365)),
                            focusedDay: _focusedDay,
                            calendarFormat: _calendarFormat,
                            startingDayOfWeek: StartingDayOfWeek.monday,
                            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                            eventLoader: (day) {
                              return provider.habits.any((h) => h.isCompletedOn(day)) ? [true] : [];
                            },
                            onDaySelected: (selectedDay, focusedDay) {
                              setState(() {
                                _selectedDay = selectedDay;
                                _focusedDay = focusedDay;
                              });
                            },
                            onFormatChanged: (format) {
                              setState(() {
                                _calendarFormat = format;
                              });
                            },
                            headerStyle: HeaderStyle(
                              formatButtonVisible: true,
                              titleCentered: true,
                              formatButtonShowsNext: false,
                              formatButtonDecoration: BoxDecoration(
                                color: AppTheme.accent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              formatButtonTextStyle: const TextStyle(color: AppTheme.accent),
                              titleTextStyle: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold),
                              leftChevronIcon: const Icon(Icons.chevron_left, color: AppTheme.textPrimary),
                              rightChevronIcon: const Icon(Icons.chevron_right, color: AppTheme.textPrimary),
                            ),
                            calendarStyle: CalendarStyle(
                              defaultTextStyle: const TextStyle(color: AppTheme.textPrimary),
                              weekendTextStyle: const TextStyle(color: AppTheme.textSecondary),
                              selectedDecoration: const BoxDecoration(
                                color: AppTheme.accent,
                                shape: BoxShape.circle,
                              ),
                              todayDecoration: BoxDecoration(
                                color: AppTheme.accent.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              markerDecoration: const BoxDecoration(
                                color: AppTheme.accent,
                                shape: BoxShape.circle,
                              ),
                              markersMaxCount: 1,
                            ),
                          ),
                        ).animate().fadeIn(delay: 150.ms),

                        // Progress card
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppTheme.accent.withOpacity(0.8),
                                const Color(0xFF8B45FF).withOpacity(0.9),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accent.withOpacity(0.3),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      total == 0
                                          ? 'Aucune habitude'
                                          : rate == 1.0
                                              ? '🎉 Parfait !'
                                              : 'En cours...',
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white.withOpacity(0.85),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '$completed / $total',
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'habitude${completed != 1 ? 's' : ''} complétée${completed != 1 ? 's' : ''}',
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white.withOpacity(0.7),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ProgressRing(
                                progress: rate,
                                size: 90,
                                strokeWidth: 8,
                                color: Colors.white,
                                child: Text(
                                  '${(rate * 100).round()}%',
                                  style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1),
                        const SizedBox(height: 28),

                        // Section title
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Habitudes du jour',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              '${provider.habits.length} total',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ).animate().fadeIn(delay: 300.ms),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // Habits list
                if (provider.habits.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        children: [
                          const Text('🌱', style: TextStyle(fontSize: 64)),
                          const SizedBox(height: 16),
                          Text(
                            'Commencez votre premier\nhabit dès aujourd\'hui !',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppTheme.textSecondary,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => HabitCard(
                          habit: provider.habits[index],
                          index: index,
                          selectedDate: _selectedDay,
                        ),
                        childCount: provider.habits.length,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddHabitSheet(),
        ),
        backgroundColor: AppTheme.accent,
        foregroundColor: Colors.white,
        elevation: 0,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Ajouter',
          style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
        ),
      ).animate().slideY(begin: 1, delay: 500.ms, duration: 400.ms, curve: Curves.easeOut),
    );
  }
}
