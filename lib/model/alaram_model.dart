import 'package:flutter/material.dart';
class Alarm {
  TimeOfDay time;
  String label;
  bool isTriggered;

  Alarm(this.time, this.label, {this.isTriggered = false});

  Map<String, dynamic> toJson() {
    return {
      'hour': time.hour,
      'minute': time.minute,
      'label': label,
      'isTriggered': isTriggered,
    };
  }

  factory Alarm.fromJson(Map<String, dynamic> json) {
    return Alarm(
      TimeOfDay(hour: json['hour'], minute: json['minute']),
      json['label'] ,
      isTriggered: json['isTriggered'] ?? false,
    );
  }
}