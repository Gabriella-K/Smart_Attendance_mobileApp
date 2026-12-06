/// Numbers the whole app agrees on. Change them here, not inside screens.
class AppConstants {
  /// The QR code changes every 30 seconds.
  static const qrSeconds = 30;

  /// Checked in more than 10 minutes after the start = late.
  static const lateAfterMinutes = 10;

  /// Campus centre (AUCA Gishushu). Check on Google Maps: right-click the campus → copy the numbers.
  /// IMPORTANT: if you change these, change onCampus() in the Firestore rules too.
  static const campusLat = -1.9507;
  static const campusLng = 30.1043;

  /// How far from the centre still counts as "on campus".
  static const campusRadiusMeters = 300;

  /// Below this, students get a warning.
  static const minAttendance = 75;
}