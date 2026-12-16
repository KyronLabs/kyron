import 'package:flutter/foundation.dart';

/// Only isolated widget tests opt in. Release builds always stay closed.
@visibleForTesting
bool debugFinancePreview = false;

bool get financialFeaturesEnabled => kDebugMode && debugFinancePreview;
