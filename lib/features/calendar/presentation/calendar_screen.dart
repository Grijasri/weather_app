import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/features/calendar/presentation/providers/calendar_provider.dart';
import 'package:weather_app/features/calendar/presentation/add_event_screen.dart';
import 'package:weather_app/features/calendar/data/model/calendar_event.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDate = DateTime.now();
  DateTime displayedMonth = DateTime.now();

  bool hasFetchedEvents = false;

  // Fetch events for all 42 visible calendar dates
  Future<void> _fetchVisibleEvents() async {
    final dates = getCalendarDates();

    final startDate = DateTime(
      dates.first.year,
      dates.first.month,
      dates.first.day,
    );

    final endDate = DateTime(
      dates.last.year,
      dates.last.month,
      dates.last.day,
    ).add(const Duration(days: 1));

    await Provider.of<CalendarProvider>(
      context,
      listen: false,
    ).fetchEvents(
      timeMin: startDate,
      timeMax: endDate,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!hasFetchedEvents) {
      hasFetchedEvents = true;
      _fetchVisibleEvents();
    }
  }

  // Change displayed month
  void changeMonth(int amount) {
    setState(() {
      displayedMonth = DateTime(
        displayedMonth.year,
        displayedMonth.month + amount,
        1,
      );
    });

    _fetchVisibleEvents();
  }

  // Check whether two dates are the same
  bool isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  // Generate exactly 42 calendar dates
  List<DateTime> getCalendarDates() {
    final firstDayOfMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month,
      1,
    );

    // Sunday = 0, Monday = 1, ..., Saturday = 6
    final startingOffset = firstDayOfMonth.weekday % 7;

    // Find the Sunday before or on the first day of the month
    final calendarStart = firstDayOfMonth.subtract(
      Duration(days: startingOffset),
    );

    // Generate 6 weeks × 7 days = 42 dates
    return List.generate(
      42,
          (index) => calendarStart.add(Duration(days: index)),
    );
  }

  // Open Add Event screen
  Future<void> openAddEvent() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEventScreen(),
      ),
    );
  }

  // Open Edit Event screen
  Future<void> editEvent(CalendarEvent event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventScreen(event: event),
      ),
    );
  }

  // Delete an event
  Future<void> deleteEvent(CalendarEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text(
          'Are you sure you want to delete this event?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await Provider.of<CalendarProvider>(
        context,
        listen: false,
      ).deleteEvent(eventId: event.id);
    }
  }

  // Return calendar to today's date
  void goToToday() {
    setState(() {
      displayedMonth = DateTime.now();
      selectedDate = DateTime.now();
    });

    _fetchVisibleEvents();
  }

  // Select a month and year
  Future<void> selectMonthAndYear() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: displayedMonth,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (selected != null && mounted) {
      setState(() {
        displayedMonth = DateTime(
          selected.year,
          selected.month,
          1,
        );

        selectedDate = selected;
      });

      _fetchVisibleEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalendarProvider>(context);

    final dates = getCalendarDates();

    // Events occurring on the selected date
    final selectedEvents = provider.events.where((event) {
      if (event.startTime == null) {
        return false;
      }

      final start = event.startTime!;
      final end = event.endTime ?? start;

      final selected = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      );

      final eventStart = DateTime(
        start.year,
        start.month,
        start.day,
      );

      final eventEnd = DateTime(
        end.year,
        end.month,
        end.day,
      );

      return !selected.isBefore(eventStart) &&
          !selected.isAfter(eventEnd);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          // Today button
          IconButton(
            onPressed: goToToday,
            icon: const Icon(Icons.today),
            tooltip: 'Today',
          ),

          // Refresh button
          IconButton(
            onPressed: _fetchVisibleEvents,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),

      body: Column(
        children: [
          // Month and year navigation
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Select month and year
                InkWell(
                  onTap: selectMonthAndYear,
                  child: Text(
                    '${_monthName(displayedMonth.month)} ${displayedMonth.year}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Previous, Today and Next buttons
                Row(
                  children: [
                    IconButton(
                      onPressed: () => changeMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),

                    TextButton(
                      onPressed: goToToday,
                      child: const Text('Today'),
                    ),

                    IconButton(
                      onPressed: () => changeMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Weekday headings
          Row(
            children: [
              'Sun',
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
            ].map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),

          // Monthly calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dates.length,
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final date = dates[index];

              final isCurrentMonth =
                  date.month == displayedMonth.month &&
                      date.year == displayedMonth.year;

              final isSelected =
              isSameDay(date, selectedDate);

              final isToday =
              isSameDay(date, DateTime.now());

              // Check whether an event covers this date
              final hasEvent = provider.events.any((event) {
                if (event.startTime == null) {
                  return false;
                }

                final start = event.startTime!;
                final end = event.endTime ?? start;

                final currentDate = DateTime(
                  date.year,
                  date.month,
                  date.day,
                );

                final eventStart = DateTime(
                  start.year,
                  start.month,
                  start.day,
                );

                final eventEnd = DateTime(
                  end.year,
                  end.month,
                  end.day,
                );

                return !currentDate.isBefore(eventStart) &&
                    !currentDate.isAfter(eventEnd);
              });

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDate = date;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : isToday
                        ? Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : isCurrentMonth
                              ? Theme.of(context)
                              .colorScheme
                              .onSurface
                              : Colors.grey,
                          fontWeight: isToday || isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),

                      const SizedBox(height: 4),

                      if (hasEvent)
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),

          const Divider(height: 24),

          // Selected date and events heading
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Events on ${selectedDate.day} '
                    '${_monthName(selectedDate.month)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Display events
          Expanded(
            child: provider.isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : provider.errorMessage != null
                ? Center(
              child: Text(provider.errorMessage!),
            )
                : selectedEvents.isEmpty
                ? const Center(
              child: Text('No events on this date'),
            )
                : ListView.builder(
              itemCount: selectedEvents.length,
              itemBuilder: (context, index) {
                final event = selectedEvents[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.event,
                      color: Colors.blue,
                    ),

                    title: Text(event.title),

                    subtitle: Text(
                      event.startTime == null
                          ? 'Time not specified'
                          : TimeOfDay.fromDateTime(
                        event.startTime!,
                      ).format(context),
                    ),

                    trailing:
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          editEvent(event);
                        } else if (value == 'delete') {
                          deleteEvent(event);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Add Event button
      floatingActionButton: FloatingActionButton(
        onPressed: openAddEvent,
        child: const Icon(Icons.add),
      ),
    );
  }

  // Get month name
  String _monthName(int month) {
    const months = [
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

    return months[month - 1];
  }
}
