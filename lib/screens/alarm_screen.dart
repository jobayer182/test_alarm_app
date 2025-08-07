import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/alarm_model.dart';
import '../notifications/notification_service.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  late Box<AlarmModel> alarmBox;

  @override
  void initState() {
    super.initState();
    alarmBox = Hive.box<AlarmModel>('alarms');
  }

  Future<void> _addAlarm() async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      DateTime now = DateTime.now();
      DateTime fullTime = DateTime(
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      final newAlarm = AlarmModel(fullTime);
      await alarmBox.add(newAlarm);

      // Schedule notification
      await NotificationService.scheduleNotification(
        id: alarmBox.length, // pseudo-unique
        title: 'Alarm',
        body: 'Your alarm for ${TimeOfDay.fromDateTime(fullTime).format(context)} is ringing!',
        scheduledDate: fullTime,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Alarm Settings"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selected Location',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 4),
            const Text(
              '78 Regents Park Rd, London\nNW1 8XL, United Kingdom',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addAlarm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
              ),
              child: const Text('Add Alarm'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Alarms',
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: alarmBox.listenable(),
                builder: (context, Box<AlarmModel> box, _) {
                  if (box.isEmpty) {
                    return const Center(
                      child: Text(
                        'No alarms set yet',
                        style: TextStyle(color: Colors.white54),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      final alarm = box.getAt(index);
                      final time = TimeOfDay.fromDateTime(alarm!.dateTime);

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          time.format(context),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                        subtitle: Text(
                          '${alarm.dateTime.day}/${alarm.dateTime.month}/${alarm.dateTime.year}',
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: Switch(
                          value: true,
                          onChanged: (val) {
                            // Future: toggle alarm active/inactive
                          },
                          activeColor: Colors.purple,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
