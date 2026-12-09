import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../domain/models/booking.dart';
import '../../../domain/models/material.dart';

/// Home reads are screen-local; they are not part of the shared contract.
final homeMaterialsProvider = FutureProvider.autoDispose<List<Material>>(
    (ref) => ref.watch(catalogRepositoryProvider).fetchMaterials());

final homeBookingsProvider = FutureProvider.autoDispose<List<Booking>>(
    (ref) => ref.watch(customerBookingRepositoryProvider).fetchMyBookings());
