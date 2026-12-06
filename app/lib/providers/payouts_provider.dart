// lib/providers/payouts_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/payouts_repository.dart';
import 'api_client_provider.dart';

final payoutsRepositoryProvider = Provider<PayoutsRepository>(
  (ref) => PayoutsRepository(ref.read(apiClientProvider)),
);
