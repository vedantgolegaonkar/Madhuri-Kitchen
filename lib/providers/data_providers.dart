import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/customer_repository.dart';
import '../data/repositories/event_repository.dart';
import '../data/repositories/quotation_repository.dart';
import '../models/customer.dart';
import '../models/event.dart';

// --- Repositories ---

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository();
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepository();
});

final quotationRepositoryProvider = Provider<QuotationRepository>((ref) {
  return QuotationRepository();
});

// --- Streams ---

final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getCustomers('');
});

final eventsStreamProvider = StreamProvider<List<Event>>((ref) {
  final repo = ref.watch(eventRepositoryProvider);
  return repo.getEvents('');
});
