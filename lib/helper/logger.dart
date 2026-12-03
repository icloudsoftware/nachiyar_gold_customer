import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Application logger that is completely silenced in release builds so no
/// customer PII, tokens, or request payloads can leak to device logs.
final Logger logger = Logger(
  level: kDebugMode ? Level.debug : Level.off,
  printer: PrettyPrinter(
    methodCount: 1,
    errorMethodCount: 5,
    lineLength: 100,
    colors: true,
    printEmojis: true,
  ),
);
