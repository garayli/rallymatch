import 'dart:ui' show TextDirection;

import 'package:intl/intl.dart' show Bidi;

/// Direction of user-typed text from its own content, so e.g. a Latin name in
/// an RTL UI ellipsizes at its end. Row/alignment still follow the UI direction.
TextDirection textDirectionOf(String s) =>
    Bidi.detectRtlDirectionality(s) ? TextDirection.rtl : TextDirection.ltr;
