import 'package:flutter/material.dart' show TimeOfDay;

/// The local date-time a form's separate date and time pickers describe.
DateTime combineDateAndTime(DateTime date, TimeOfDay time) =>
    DateTime(date.year, date.month, date.day, time.hour, time.minute);

/// True when [dt] is already past. Every date + time form (match request,
/// "Maç Başlat", lobby) rejects such a slot with `pastTimeNotAllowed`.
bool isPastDateTime(DateTime dt, {DateTime? now}) =>
    dt.isBefore(now ?? DateTime.now());
