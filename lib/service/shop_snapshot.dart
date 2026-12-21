import 'dart:convert';
import '../model/customer.dart';
import '../model/fee_quote.dart';
import '../model/motorbike.dart';
import '../model/payment.dart';
import '../model/rental.dart';
import 'customer_service.dart';
import 'motorbike_service.dart';
import 'rental_service.dart';

// ---------- from storage/shop_snapshot.dart ----------
/// Turns all the shop data into one JSON text (to save it on the device) and
/// back. Pure Dart, so it is tested like the services.
///
/// Saved: customers, motorbikes, rentals (with their payments).
/// Not saved: the status of a motorbike (it is "rented" when it has an active rental).
class ShopSnapshot {
  static const int version = 1;

  static String encode({
    required CustomerService customers,
    required MotorbikeService motorbikes,
    required RentalService rentals,
  }) {
    final data = <String, Object?>{
      'version': version,
      'customers': [
        for (final c in customers.all) {'id': c.id, 'name': c.name, 'phone': c.phone},
      ],
      'motorbikes': [
        for (final m in motorbikes.list())
          {
            'id': m.id,
            'plateNumber': m.plateNumber,
            'type': m.type.name,
            'dailyPriceCents': m.dailyPriceCents,
          },
      ],
      'rentals': [
        for (final r in rentals.all)
          {
            'id': r.id,
            'customerId': r.customer.id,
            'motorbikeId': r.motorbike.id,
            'bikeType': r.bikeType.name,
            'dailyPriceCents': r.dailyPriceCents,
            'startDate': _dateText(r.startDate),
            'endDate': _dateText(r.endDate),
            'status': r.status.name,
            'returnedDate': r.returnedDate == null ? null : _dateText(r.returnedDate!),
            'payments': [
              for (final p in r.payments)
                {
                  'id': p.id,
                  'amountCents': p.amountCents,
                  'date': _dateText(p.date),
                  'method': p.method.name,
                },
            ],
          },
      ],
    };
    return jsonEncode(data);
  }

  /// Loads the data into the services. Everything is read and checked first,
  /// so the services are not changed if the text is damaged
  /// (a [FormatException] or [ArgumentError] is thrown).
  static void restore(
    String json, {
    required CustomerService customers,
    required MotorbikeService motorbikes,
    required RentalService rentals,
  }) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    if (data['version'] != version) {
      throw const FormatException('Unknown data version');
    }

    final customerList = <Customer>[
      for (final item in data['customers'] as List<dynamic>)
        Customer(
          (item as Map<String, dynamic>)['id'] as String,
          item['name'] as String,
          item['phone'] as String,
        ),
    ];
    final motorbikeList = <Motorbike>[
      for (final item in data['motorbikes'] as List<dynamic>)
        Motorbike(
          (item as Map<String, dynamic>)['id'] as String,
          item['plateNumber'] as String,
          item['dailyPriceCents'] as int,
          type: MotorbikeType.values.byName(item['type'] as String),
        ),
    ];
    final customerById = {for (final c in customerList) c.id: c};
    final motorbikeById = {for (final m in motorbikeList) m.id: m};

    final rentalList = <Rental>[];
    for (final item in data['rentals'] as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      final customer = customerById[map['customerId']];
      final bike = motorbikeById[map['motorbikeId']];
      if (customer == null || bike == null) {
        throw const FormatException('A rental points to a missing customer or motorbike');
      }
      final returned = map['returnedDate'] as String?;
      rentalList.add(Rental.restore(
        id: map['id'] as String,
        customer: customer,
        motorbike: bike,
        quote: FeeQuote(
          bikeType: MotorbikeType.values.byName(map['bikeType'] as String),
          dailyPriceCents: map['dailyPriceCents'] as int,
          startDate: DateTime.parse(map['startDate'] as String),
          endDate: DateTime.parse(map['endDate'] as String),
        ),
        status: RentalStatus.values.byName(map['status'] as String),
        returnedDate: returned == null ? null : DateTime.parse(returned),
        payments: [
          for (final p in map['payments'] as List<dynamic>)
            Payment(
              (p as Map<String, dynamic>)['id'] as String,
              p['amountCents'] as int,
              DateTime.parse(p['date'] as String),
              method: PaymentMethod.values.byName(p['method'] as String),
            ),
        ],
      ));
    }

    final busyBikes = <String>{};
    for (final rental in rentalList.where((r) => r.isActive)) {
      if (!busyBikes.add(rental.motorbike.id)) {
        throw const FormatException('A motorbike has two active rentals');
      }
    }

    customers.replaceAll(customerList);
    motorbikes.replaceAll(motorbikeList);
    rentals.replaceAll(rentalList);
  }

  /// 2026-11-26 -> "2026-11-26"
  static String _dateText(DateTime date) => date.toIso8601String().substring(0, 10);
}
