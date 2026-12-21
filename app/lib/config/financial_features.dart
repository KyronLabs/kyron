import 'package:flutter/foundation.dart';

import 'supabase_config.dart';

/// Release and profile builds never expose the experimental wallet, even
/// when connected to the internal API. Debug previews stay on the test host.
bool get financialFeaturesEnabled => allowFinance(
      debug: kDebugMode,
      origin: SupabaseConfig.apiOrigin,
    );

@visibleForTesting
bool allowFinance({required bool debug, required String origin}) =>
    debug && origin == 'https://kyron-play-test-api-77rm.onrender.com';
