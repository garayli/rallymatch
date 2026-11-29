import 'package:flutter/services.dart';

/// Letters of any script, spaces, hyphen and apostrophes only. \p{M} keeps
/// combining marks, which some keyboards emit for accented letters.
final nameInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(
    RegExp(r"[\p{L}\p{M} '’\-]", unicode: true),
  ),
];

final _hasLetter = RegExp(r'\p{L}', unicode: true);

/// True when [name] has at least two whitespace-separated words that each
/// contain a letter ("Ada Yılmaz"; not "Ada" or "- -").
bool hasFullName(String name) =>
    name.trim().split(RegExp(r'\s+')).where(_hasLetter.hasMatch).length >= 2;
