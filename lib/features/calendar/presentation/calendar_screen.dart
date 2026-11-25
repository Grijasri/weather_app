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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!hasFetchedEvents) {
      hasFetchedEvents = true;
      Provider.of<CalendarProvider>(context, listen: false)
          .fetchEvents();
    }
  }

  void changeMonth(int amount) {
    setState(() {
      displayedMonth = DateTime(
        displayedMonth.year,
        displayedMonth.month + amount,
      );
    });
  }

  bool isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  List<DateTime> getCalendarDates() {
    final firstDay =
    DateTime(displayedMonth.year, displayedMonth.month, 1);

    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;

    final startingWeekday = firstDay.weekday % 7;

    final totalCells = ((startingWeekday + daysInMonth + 6) ~/ 7) * 7;

    return List.generate(totalCells, (index) {
      return DateTime(
        displayedMonth.year,
        displayedMonth.month,
        index - startingWeekday + 1,
      );
    });
  }

  void openAddEvent() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEventScreen(),
      ),
    );

    if (mounted) {
      Provider.of<CalendarProvider>(context, listen: false)
          .fetchEvents();
    }
  }

  void editEvent(CalendarEvent event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventScreen(event: event),
      ),
    );

    if (mounted) {
      Provider.of<CalendarProvider>(context, listen: false)
          .fetchEvents();
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalendarProvider>(context);
    final dates = getCalendarDates();

    final selectedEvents = provider.events.where((event) {
      return event.startTime != null &&
          isSameDay(event.startTime!, selectedDate);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                displayedMonth = DateTime.now();
                selectedDate = DateTime.now();
              });
            },
            icon: const Icon(Icons.today),
            tooltip: 'Today',
          ),
          IconButton(
            onPressed: () {
              provider.fetchEvents();
            },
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
                Text(
                  '${_monthName(displayedMonth.month)} ${displayedMonth.year}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => changeMonth(-1),
                      icon: const Icon(Icons.chevron_left),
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
              'Sun', 'Mon', 'Tue', 'Wed',
              'Thu', 'Fri', 'Sat'
            ].map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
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
                  date.month == displayedMonth.month;

              final isSelected =
              isSameDay(date, selectedDate);

              final isToday =
              isSameDay(date, DateTime.now());

              final hasEvent = provider.events.any((event) {
                return event.startTime != null &&
                    isSameDay(event.startTime!, date);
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
                        .colorScheme.primaryContainer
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
                              .colorScheme.onSurface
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

          // Selected date and events
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
                    trailing: PopupMenuButton<String>(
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

      floatingActionButton: FloatingActionButton(
        onPressed: openAddEvent,
        child: const Icon(Icons.add),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];

    return months[month - 1];
  }
}
