import 'package:flutter/services.dart';

/// Longest full name the name fields accept (characters, as the user sees
/// them). Long enough for multi-part names, short enough for cards and chats.
const kNameMaxLength = 50;

/// Letters of any script, spaces, hyphen and apostrophes only. \p{M} keeps
/// combining marks, which some keyboards emit for accented letters.
/// Input past [kNameMaxLength] is dropped.
final nameInputFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.allow(
    RegExp(r"[\p{L}\p{M} '’\-]", unicode: true),
  ),
  LengthLimitingTextInputFormatter(kNameMaxLength),
];

final _hasLetter = RegExp(r'\p{L}', unicode: true);

/// True when [name] has at least two whitespace-separated words that each
/// contain a letter ("Ada Yılmaz"; not "Ada" or "- -").
bool hasFullName(String name) =>
    name.trim().split(RegExp(r'\s+')).where(_hasLetter.hasMatch).length >= 2;
