import 'package:flutter_test/flutter_test.dart';
import 'package:moto_rent/moto_rent.dart';

/// Checks that [action] throws a [T] whose text contains [message].
void expectError<T extends Object>(void Function() action, String message) {
  try {
    action();
  } catch (e) {
    expect(e, isA<T>());
    expect(e.toString().contains(message), isTrue);
    return;
  }
  throw AssertionError('Expected $T containing "$message" but nothing was thrown');
}

void main() {
  late DateTime today;
  late CustomerService customers;
  late MotorbikeService bikes;
  late RentalService rentals;
  late PaymentService payments;
  var counter = 0;

  DateTime day(int month, int d) => DateTime.utc(2026, month, d);

  setUp(() {
    today = day(11, 26);
    customers = CustomerService();
    bikes = MotorbikeService();
    rentals = RentalService(motorbikes: bikes, clock: () => today);
    payments = PaymentService(rentals: rentals);
  });

  /// Creates a new customer + bike and rents it from [start] for [days] days.
  Rental rent({
    MotorbikeType type = MotorbikeType.scooter,
    int price = 800,
    int days = 3,
    DateTime? start,
  }) {
    counter++;
    final customer =
        customers.add(name: 'Customer $counter', phone: '0${10000000 + counter}');
    final bike = bikes.add(
      plateNumber: '${counter}A-${1000 + counter}',
      type: type,
      dailyPriceCents: price,
    );
    final from = start ?? today;
    return rentals.createRental(customer, bike, from, from.add(Duration(days: days)));
  }

  // ------------------------------------------------------------------ util
  group('Money helpers', () {
    test('formatCents', () {
      expect(formatCents(1400), equals('\$14.00'));
      expect(formatCents(5), equals('\$0.05'));
      expect(formatCents(0), equals('\$0.00'));
      expect(formatCents(-250), equals('-\$2.50'));
    });

    test('parseMoney rejects bad text', () {
      for (final bad in ['', 'abc', '-5', '1.234', '1,5', '1.']) {
        expectError<ArgumentError>(() => parseMoney(bad), 'valid amount');
      }
    });
  });

  // ----------------------------------------------------------------- model
  group('Motorbike model', () {
    test('plate is cleaned and made uppercase', () {
      expect(Motorbike('M1', ' 1a-1234 ', 800).plateNumber, equals('1A-1234'));
    });

    test('price must be more than 0 and not crazy high', () {
      expectError<ArgumentError>(() => Motorbike('M1', '1A-1234', 0), 'more than 0');
      expectError<ArgumentError>(() => Motorbike('M1', '1A-1234', -5), 'more than 0');
      expectError<ArgumentError>(() => Motorbike('M1', '1A-1234', 100001), 'too high');
    });
  });

  group('Customer model', () {
    test('bad phone is rejected', () {
      for (final bad in ['', '12345', 'abcdefghi', '0123456789012']) {
        expectError<ArgumentError>(() => Customer('C1', 'A', bad), 'Phone number');
      }
    });
  });

  // -------------------------------------------------- customer & bike service
  group('CustomerService', () {
    test('same phone twice is rejected and nothing is added', () {
      customers.add(name: 'Dara', phone: '098765432');
      expectError<ArgumentError>(
          () => customers.add(name: 'Other', phone: '098 765 432'), 'already exists');
      expect(customers.all, hasLength(1));
      expect(customers.add(name: 'Sokha', phone: '012345678').id, equals('C2'));
    });
  });

  group('MotorbikeService', () {
    test('same plate twice is rejected, even with other letters case', () {
      bikes.add(plateNumber: '1A-1234', dailyPriceCents: 800);
      expectError<ArgumentError>(
          () => bikes.add(plateNumber: '1a-1234', dailyPriceCents: 900), 'already exists');
      expect(bikes.list(), hasLength(1));
    });
  });

  // ------------------------------------------------------------------ fees
  group('Rental fee rules', () {
    test('3 days x \$8.00 = \$24.00 (the wireframe example)', () {
      final r = rent(price: 800, days: 3);
      expect(r.rentalDays, equals(3));
      expect(r.baseFeeCents, equals(2400));
      expect(r.discountPercent, equals(0));
      expect(r.totalFeeCents(today), equals(2400));
      expect(r.balanceCents(today), equals(2400));
    });

    test('boundary: same day counts as 1 day', () {
      final bike = bikes.add(plateNumber: '1A-1234', dailyPriceCents: 800);
      expect(rentals.calculateFee(bike, day(11, 1), day(11, 1)).rentalFeeCents, equals(800));
      expect(rent(days: 0).rentalDays, equals(1));
    });

    test('10% discount from 7 days', () {
      final r = rent(price: 1000, days: 7);
      expect(r.discountPercent, equals(10));
      expect(r.discountCents, equals(700));
      expect(r.rentalFeeCents, equals(6300));
    });

    test('big bike needs at least 2 days', () {
      expectError<ArgumentError>(
          () => rent(type: MotorbikeType.big, price: 2000, days: 1), 'at least 2 days');
      expectError<ArgumentError>(
          () => rent(type: MotorbikeType.big, price: 2000, days: 0), 'at least 2 days');
      expect(rent(type: MotorbikeType.big, price: 2000, days: 2).rentalDays, equals(2));
    });

    test('end date before start date is rejected', () {
      expectError<ArgumentError>(
          () => rent(days: -2), 'End date cannot be before start date');
    });
  });

  group('Late fee rules', () {
    test('scooter: 2 days late = 2 x 1.5 x \$8.00 = \$24.00', () {
      final r = rent(price: 800, days: 3);
      today = day(12, 1);
      expect(r.lateDays(today), equals(2));
      expect(r.lateFeePerDayCents, equals(1200));
      expect(r.lateFeeCents(today), equals(2400));
      expect(r.totalFeeCents(today), equals(4800));
      expect(r.isOverdue(today), isTrue);
    });
  });

  // -------------------------------------------------------------- creating
  group('Creating a rental', () {
    test('first rental is R1, active, and the bike becomes rented', () {
      final r = rent();
      expect(r.id, equals('R1'));
      expect(r.isActive, isTrue);
      expect(r.motorbike.isRented, isTrue);
      expect(rentals.isMotorbikeAvailable(r.motorbike), isFalse);
    });

    test('a rented bike cannot be rented again, nothing is created', () {
      final first = rent();
      final other = customers.add(name: 'Vanna', phone: '077112233');
      expectError<StateError>(
          () => rentals.createRental(other, first.motorbike, today, day(11, 30)),
          'already rented');
      expect(rentals.rentals(), hasLength(1));
    });
  });

  // -------------------------------------------------------------- payments
  group('Payments (the customer pays the full balance only)', () {
    test('pay the full balance: balance becomes 0', () {
      final r = rent(price: 800, days: 3); // 2400
      final p = payments.payFullBalance(r);
      expect(p.amountCents, equals(2400));
      expect(r.paidCents, equals(2400));
      expect(payments.getBalance(r), equals(0));
    });

    test('a part of the price is rejected, nothing is saved', () {
      final r = rent(); // 2400
      expectError<ArgumentError>(() => payments.recordPayment(r, 1000), 'full balance (\$24.00)');
      expect(r.paidCents, equals(0));
      expect(payments.all, isEmpty);
    });

    test('more than the price is rejected, nothing is saved', () {
      final r = rent(); // 2400
      expectError<ArgumentError>(() => payments.recordPayment(r, 2500), 'full balance');
      expect(r.paidCents, equals(0));
      expect(payments.all, isEmpty);
    });
  });

  // --------------------------------------------------------------- returns
  group('Returning a motorbike', () {
    test('return WITHOUT payment is blocked (the bug teacher found)', () {
      final r = rent(); // 2400 unpaid
      expectError<StateError>(() => rentals.returnMotorbike(r), 'Pay the balance');
      expect(r.isActive, isTrue);
      expect(r.motorbike.isRented, isTrue);
    });

    test('return after full payment works', () {
      final r = rent();
      payments.payFullBalance(r);
      rentals.returnMotorbike(r);
      expect(r.isReturned, isTrue);
      expect(r.returnedDate, equals(today));
      expect(r.motorbike.isAvailable, isTrue);
    });
  });

  // -------------------------------------------------------------- warnings
  group('Warnings for the owner', () {
    test('ends tomorrow and unpaid -> dueSoon', () {
      final r = rent(days: 1);
      final w = rentals.warningsFor(r).single;
      expect(w.type, equals(WarningType.dueSoon));
      expect(w.message.contains('tomorrow'), isTrue);
      expect(w.message.contains('\$8.00'), isTrue);
    });

    test('late and unpaid -> lateReturn + latePayment', () {
      final r = rent(price: 800, days: 3);
      today = day(12, 1);
      final warnings = rentals.warningsFor(r);
      expect(warnings, hasLength(2));
      expect(warnings[0].type, equals(WarningType.lateReturn));
      expect(warnings[0].message.contains('2 days late'), isTrue);
      expect(warnings[0].message.contains('\$24.00'), isTrue);
      expect(warnings[1].type, equals(WarningType.latePayment));
      expect(warnings[1].message.contains('\$48.00'), isTrue);
    });
  });

  // ---------------------------------------------------- saved on the device
  group('Saving and loading the data (ShopSnapshot)', () {
    /// Builds a shop with an active unpaid rental, an active paid rental and a returned one.
    String buildAndEncode() {
      final a = rent(price: 800, days: 3); // R1, will be returned
      payments.payFullBalance(a);
      rentals.returnMotorbike(a);
      rent(price: 1200, days: 3, type: MotorbikeType.big); // R2, unpaid
      final c = rent(price: 1000, days: 2); // R3, paid
      payments.payFullBalance(c, method: PaymentMethod.bankTransfer);
      return ShopSnapshot.encode(customers: customers, motorbikes: bikes, rentals: rentals);
    }

    ({CustomerService c, MotorbikeService m, RentalService r, PaymentService p}) emptyShop() {
      final c = CustomerService();
      final m = MotorbikeService();
      final r = RentalService(motorbikes: m, clock: () => today);
      return (c: c, m: m, r: r, p: PaymentService(rentals: r));
    }

    test('round trip: the data comes back the same', () {
      final json = buildAndEncode();
      final shop = emptyShop();
      ShopSnapshot.restore(json, customers: shop.c, motorbikes: shop.m, rentals: shop.r);

      expect(shop.c.all, hasLength(3));
      expect(shop.m.list(), hasLength(3));
      expect(shop.r.rentals(), hasLength(3));

      final r1 = shop.r.rentals().last; // oldest
      expect(r1.id, equals('R1'));
      expect(r1.isReturned, isTrue);
      expect(r1.returnedDate, equals(today));
      expect(r1.payments.single.amountCents, equals(2400));

      final r2 = shop.r.rentals()[1];
      expect(r2.bikeType, equals(MotorbikeType.big));
      expect(r2.balanceCents(today), equals(3600));

      final r3 = shop.r.rentals().first;
      expect(r3.payments.single.method, equals(PaymentMethod.bankTransfer));
      expect(shop.p.collectedOn(today), equals(2400 + 2000));
    });

    test('damaged text is refused and the shop is not changed', () {
      final shop = emptyShop();
      shop.c.add(name: 'Keep', phone: '098765432');
      for (final bad in ['not json', '{}', '{"version": 99}', '[]']) {
        var failed = false;
        try {
          ShopSnapshot.restore(bad, customers: shop.c, motorbikes: shop.m, rentals: shop.r);
        } catch (_) {
          failed = true;
        }
        expect(failed, isTrue);
      }
      expect(shop.c.all.single.name, equals('Keep'));
    });
  });

}
