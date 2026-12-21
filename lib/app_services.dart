import 'package:moto_rent/moto_rent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/common.dart';

/// One place that holds the services, so every screen uses the same data.
/// (Simple on purpose: no extra state package.)
/// The data is saved on the device after every change and loaded at start.
class AppServices {
  AppServices._();

  static final AppServices instance = AppServices._();

  final CustomerService customers = CustomerService();
  final MotorbikeService motorbikes = MotorbikeService();
  late final RentalService rentals = RentalService(motorbikes: motorbikes);
  late final PaymentService payments = PaymentService(rentals: rentals);

  final SharedPrefsStore _store = SharedPrefsStore();

  /// Loads the saved data. First start (nothing saved): sample data if
  /// [useDemoData] is true, else an empty shop.
  Future<void> load({required bool useDemoData}) async {
    try {
      final json = await _store.read();
      if (json != null) {
        ShopSnapshot.restore(
          json,
          customers: customers,
          motorbikes: motorbikes,
          rentals: rentals,
        );
        return;
      }
    } catch (_) {
      // Saved data is damaged or cannot be read: start again with a clean shop.
    }
    if (useDemoData) {
      loadDemoData();
      await save();
    }
  }

  /// Saves everything on the device. Screens call it after each change.
  Future<void> save() async {
    try {
      await _store.write(
        ShopSnapshot.encode(customers: customers, motorbikes: motorbikes, rentals: rentals),
      );
    } catch (_) {
      // Saving is not possible now. The app keeps working with the data in memory.
    }
  }

  /// Text of the badge on a rental tile: Returned / Due $24.00 / Paid.
  String badgeLabelOf(Rental rental) {
    if (rental.isReturned) return 'Returned';
    final balance = payments.getBalance(rental);
    return balance > 0 ? 'Due ${formatCents(balance)}' : 'Paid';
  }

  /// "26–29 Nov 2026" or "26–29 Nov 2026 | 2 days late".
  String periodOf(Rental rental) {
    final period = formatPeriod(rental.startDate, rental.endDate);
    if (!rental.isOverdue(rentals.today)) return period;
    final days = rental.lateDays(rentals.today);
    return '$period | $days day${days == 1 ? '' : 's'} late';
  }

  /// Color of that badge: Returned light blue, Due yellow, Paid dark blue.
  BadgeType badgeTypeOf(Rental rental) {
    if (rental.isReturned) return BadgeType.neutral;
    return payments.getBalance(rental) > 0 ? BadgeType.danger : BadgeType.success;
  }

  /// Sample data like the wireframes, dates are relative to today.
  void loadDemoData() {
    final dara = customers.add(name: 'Dara', phone: '098765432');
    final sokha = customers.add(name: 'Sokha', phone: '012345678');

    final bike1 = motorbikes.add(plateNumber: '1A-1234', dailyPriceCents: 800);
    motorbikes.add(
      plateNumber: '2B-5678',
      type: MotorbikeType.manual,
      dailyPriceCents: 1000,
    );
    motorbikes.add(plateNumber: '3C-9012', dailyPriceCents: 700);
    final bike4 = motorbikes.add(
      plateNumber: '4D-3456',
      type: MotorbikeType.big,
      dailyPriceCents: 1200,
    );

    final today = rentals.today;
    final sokhaStart = today.subtract(const Duration(days: 2));
    rentals.createRental(sokha, bike1, sokhaStart, sokhaStart.add(const Duration(days: 3)));
    final daraStart = today.subtract(const Duration(days: 1));
    rentals.createRental(dara, bike4, daraStart, daraStart.add(const Duration(days: 3)));
  }
}

// ---------- from storage/shared_prefs_store.dart ----------
/// Keeps the saved shop data (one JSON text) on the device.
/// On a phone it uses the app storage, in Chrome the browser storage.
class SharedPrefsStore {
  static const String _key = 'moto_rent_data_v1';

  Future<String?> read() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  Future<void> write(String json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, json);
  }
}
