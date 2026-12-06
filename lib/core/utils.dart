import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Random code like "K7PX2M". No 0/O or 1/I so nobody confuses them.
String randomCode([int length = 6]) {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
}

/// A random id made the first time the app runs on a device, then remembered.
/// It is how we know "this phone" (one device = one check-in per session).
Future<String> getDeviceId() async {
  final prefs = await SharedPreferences.getInstance();
  var id = prefs.getString('deviceId');
  if (id == null) {
    id = randomCode(20);
    await prefs.setString('deviceId', id);
  }
  return id;
}

String greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// 9:05 -> "09:05"
String formatTime(DateTime? t) => t == null ? '--:--' : '${_two(t.hour)}:${_two(t.minute)}';

/// 6 Dec 2026 -> "06/12/2026"
String formatDate(DateTime? t) => t == null ? '' : '${_two(t.day)}/${_two(t.month)}/${t.year}';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}