
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../view_model/alaram_provider.dart';
import '../view_model/weather_provider.dart';


class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  double? _latitude;
  double? _longitude;
  String _locationStatus = "Getting location...";

  @override
  void initState() {
    super.initState();
    _startClock();
    _getLocation();
  }

  void _startClock() {
    _timer = Timer.periodic(Duration(seconds: 1), (_) {
      setState(() {
        _currentTime = DateTime.now();
      });

      _checkAlarms();
    });
  }

  void _checkAlarms() {
    final alarmProvider = context.read<AlarmProvider>();

    for (int i = 0; i < alarmProvider.alarms.length; i++) {
      final alarm = alarmProvider.alarms[i];

      if (!alarm.isTriggered &&
          alarm.time.hour == _currentTime.hour &&
          alarm.time.minute == _currentTime.minute) {

        alarmProvider.markTriggered(i);
        _showAlarmDialog(alarm.time, alarm.label);
      }
    }
  }

  void _showAlarmDialog(TimeOfDay time, String label) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("⏰ $label"),
        content: Text("Alarm ringing at ${time.format(context)}"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Stop"),
          )
        ],
      ),
    );
  }

  Future<void> _getLocation() async {
    PermissionStatus permission = await Permission.location.request();

    if (!permission.isGranted) {
      setState(() {
        _locationStatus = "Permission denied";
      });
      return;
    }

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationStatus = "Location Loaded";
      });

      context.read<WeatherProvider>().fetchWeather(
        position.latitude,
        position.longitude,
      );

    } catch (e) {
      setState(() {
        _locationStatus = "Failed to get location";
      });
    }
  }

  // ADD ALARM WITH LABEL
  Future<void> _addAlarm() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {

      TextEditingController labelController = TextEditingController();

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Enter Alarm Label"),
          content: TextField(
            controller: labelController,
            decoration: InputDecoration(
              hintText: "e.g. Wake Up",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                String label = labelController.text.trim();
                if (label.isEmpty) label = "Alarm";

                context.read<AlarmProvider>().addAlarm(picked, label);
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Alarm set for ${picked.format(context)}"),
                  ),
                );
              },
              child: Text("Save"),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime(DateTime time) =>
      "${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}";

  String _formatDate(DateTime time) =>
      "${time.day}/${time.month}/${time.year}";

  @override
  Widget build(BuildContext context) {

    final weatherProvider = context.watch<WeatherProvider>();
    final alarmProvider = context.watch<AlarmProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,

      floatingActionButton: FloatingActionButton(
        onPressed: _addAlarm,
        backgroundColor: Colors.white,
        child: Icon(Icons.add_alarm, color: Colors.black),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF7F7FD5),
              Color(0xFF86A8E7),
              Color(0xFF91EAE4),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [

              SizedBox(height: 40),

              /// TIME
              Text(
                _formatTime(_currentTime),
                style: TextStyle(
                  fontSize: 70,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                ),
              ),

              Text(
                _formatDate(_currentTime),
                style: TextStyle(color: Colors.white70),
              ),

              SizedBox(height: 30),

              /// WEATHER
              if (weatherProvider.isLoading)
                CircularProgressIndicator(color: Colors.white)

              else if (weatherProvider.temperature != null)
                Column(
                  children: [
                    Text(
                      "${weatherProvider.temperature} °C",
                      style: TextStyle(fontSize: 22, color: Colors.white),
                    ),
                  ],
                )

              else
                Text(
                  "Weather is Getting....",
                  style: TextStyle(color: Colors.white70),
                ),

              SizedBox(height: 30),

              Divider(color: Colors.white54),

              /// ALARM LIST
              Expanded(
                child: alarmProvider.alarms.isEmpty
                    ? Center(
                  child: Text(
                    "No Alarms Set",
                    style: TextStyle(color: Colors.white),
                  ),
                )
                    : ListView.builder(
                  itemCount: alarmProvider.alarms.length,
                  itemBuilder: (context, index) {

                    final alarm = alarmProvider.alarms[index];

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.deepPurple.shade400,
                            Colors.deepPurple.shade700,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),

                        onTap: () async {
                          TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: alarm.time,
                          );

                          if (picked != null) {
                            TextEditingController labelController =
                            TextEditingController(text: alarm.label);

                            await showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: const Text("Edit Alarm"),
                                content: TextField(
                                  controller: labelController,
                                  decoration: const InputDecoration(
                                    hintText: "Alarm label",
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Cancel"),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      String newLabel =
                                      labelController.text.trim();
                                      if (newLabel.isEmpty) newLabel = "Alarm";

                                      alarmProvider.updateAlarm(
                                          index, picked, newLabel);

                                      Navigator.pop(context);

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Alarm updated to ${picked.format(context)}",
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text("Update"),
                                  ),
                                ],
                              ),
                            );
                          }
                        },

                        // 🕒 TIME
                        title: Text(
                          alarm.time.format(context),
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),

                        // 🏷 LABEL
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            alarm.label,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ),

                        // 🗑 DELETE BUTTON
                        trailing: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.white),
                            onPressed: () {
                              alarmProvider.removeAlarm(index);
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}