
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/features/calendar/presentation/providers/calendar_provider.dart';
import 'package:weather_app/features/calendar/data/model/calendar_event.dart';

class AddEventScreen extends StatefulWidget {
  final CalendarEvent? event;

  const AddEventScreen({
    super.key,
    this.event,
  });

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController =
  TextEditingController();

  final TextEditingController _descriptionController =
  TextEditingController();

  DateTime? selectedStartDate;
  DateTime? selectedEndDate;

  TimeOfDay? selectedStartTime;
  TimeOfDay? selectedEndTime;

  bool get isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();

    // Fill the form when editing an existing event
    if (widget.event != null) {
      final event = widget.event!;

      _titleController.text = event.title;
      _descriptionController.text = event.description ?? '';

      selectedStartDate = event.startTime?.toLocal();
      selectedEndDate = event.endTime?.toLocal();

      if (selectedStartDate != null) {
        selectedStartTime =
            TimeOfDay.fromDateTime(selectedStartDate!);
      }

      if (selectedEndDate != null) {
        selectedEndTime =
            TimeOfDay.fromDateTime(selectedEndDate!);
      }
    }
  }

  Future<void> pickDate(bool isStart) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart
          ? selectedStartDate ?? DateTime.now()
          : selectedEndDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        if (isStart) {
          selectedStartDate = date;
        } else {
          selectedEndDate = date;
        }
      });
    }
  }

  Future<void> pickTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStart
          ? selectedStartTime ?? TimeOfDay.now()
          : selectedEndTime ?? TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        if (isStart) {
          selectedStartTime = time;
        } else {
          selectedEndTime = time;
        }
      });
    }
  }

  Future<void> saveEvent() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedStartDate == null ||
        selectedEndDate == null ||
        selectedStartTime == null ||
        selectedEndTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select start and end date and time',
          ),
        ),
      );
      return;
    }

    final startTime = DateTime(
      selectedStartDate!.year,
      selectedStartDate!.month,
      selectedStartDate!.day,
      selectedStartTime!.hour,
      selectedStartTime!.minute,
    );

    final endTime = DateTime(
      selectedEndDate!.year,
      selectedEndDate!.month,
      selectedEndDate!.day,
      selectedEndTime!.hour,
      selectedEndTime!.minute,
    );

    if (!endTime.isAfter(startTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time'),
        ),
      );
      return;
    }

    final provider = context.read<CalendarProvider>();

    bool success;

    if (isEditing) {
      // Update existing event
      success = await provider.updateEvent(
        eventId: widget.event!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startTime: startTime,
        endTime: endTime,
      );
    } else {
      // Create new event
      success = await provider.createEvent(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startTime: startTime,
        endTime: endTime,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Event updated successfully'
                : 'Event created successfully',
          ),
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ??
                'Failed to save event',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CalendarProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Event' : 'Create Event',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Event Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter event title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 20),

              const Text(
                'Start Date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              ElevatedButton(
                onPressed: () => pickDate(true),
                child: Text(
                  selectedStartDate == null
                      ? 'Select Start Date'
                      : selectedStartDate.toString().split(' ')[0],
                ),
              ),

              const Text(
                'Start Time',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              ElevatedButton(
                onPressed: () => pickTime(true),
                child: Text(
                  selectedStartTime?.format(context) ??
                      'Select Start Time',
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'End Date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              ElevatedButton(
                onPressed: () => pickDate(false),
                child: Text(
                  selectedEndDate == null
                      ? 'Select End Date'
                      : selectedEndDate.toString().split(' ')[0],
                ),
              ),

              const Text(
                'End Time',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              ElevatedButton(
                onPressed: () => pickTime(false),
                child: Text(
                  selectedEndTime?.format(context) ??
                      'Select End Time',
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isLoading
                      ? null
                      : saveEvent,
                  child: provider.isLoading
                      ? const CircularProgressIndicator()
                      : Text(
                    isEditing ? 'Update Event' : 'Save Event',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

