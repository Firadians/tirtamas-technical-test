import 'dart:io';

import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'https://broadcast-pronto-willpower.ngrok-free.dev';
    }

    if (Platform.isAndroid) {
      return 'https://broadcast-pronto-willpower.ngrok-free.dev';
    }

    return 'https://broadcast-pronto-willpower.ngrok-free.dev';
  }
}
