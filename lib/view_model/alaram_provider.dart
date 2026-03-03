import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/alaram_model.dart';


class AlarmProvider extends ChangeNotifier {
  final List<Alarm> _alarms = [];

  List<Alarm> get alarms => _alarms;

  AlarmProvider() {
    loadAlarms();
  }

  /// Save alarms
  Future<void> saveAlarms() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> alarmList =
    _alarms.map((alarm) => jsonEncode(alarm.toJson())).toList();

    await prefs.setStringList('alarms', alarmList);
  }

  /// Load alarms
  Future<void> loadAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final alarmList = prefs.getStringList('alarms');

    if (alarmList != null) {
      _alarms.clear();

      for (String alarmString in alarmList) {
        final Map<String, dynamic> json =
        jsonDecode(alarmString);
        _alarms.add(Alarm.fromJson(json));
      }

      notifyListeners();
    }
  }

  /// Add alarm with auto label
  void addAlarm(TimeOfDay time, String label) {

    //If user leaves empty → auto generate label
    if (label.trim().isEmpty) {
      label = "Alarm ${_alarms.length + 1}";
    }

    _alarms.add(Alarm(time, label));

    saveAlarms();
    notifyListeners();
  }

  /// Remove alarm
  void removeAlarm(int index) {
    _alarms.removeAt(index);
    saveAlarms();
    notifyListeners();
  }

  /// Mark triggered
  void markTriggered(int index) {
    _alarms[index].isTriggered = true;
    saveAlarms();
    notifyListeners();
  }

  /// Update alarm
  void updateAlarm(
      int index,
      TimeOfDay newTime,
      String newLabel,
      ) {

    if (newLabel.trim().isEmpty) {
      newLabel = "Alarm ${index + 1}";
    }

    _alarms[index].time = newTime;
    _alarms[index].label = newLabel;
    _alarms[index].isTriggered = false;

    saveAlarms();
    notifyListeners();
  }
}