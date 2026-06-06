import 'package:flutter/foundation.dart';
import 'dart:io';

/// true somente em Android e iOS — plataformas com suporte a google_mobile_ads.
bool get isAdSupported =>
    !kIsWeb && (Platform.isAndroid || Platform.isIOS);
