# MotoRent: notes for the jury

App for the **shop owner / staff** (one user, no login). Built on the Milestone 2 code
(`Rental` knows its `Customer` and `Motorbike`, `PaymentService`, `RentalService`),
with the teacher's feedback fixed.

Layers: `lib/model` (data + rules of one object), `lib/service` (rules between objects),
`test`. The Flutter screens and shared widgets are in `lib/screens`. Saving is in `lib/service/shop_snapshot.dart` and `lib/app_services.dart`.

## Milestone 2 checklist

| Teacher asked | Where |
|---|---|
| At least 3 classes | Customer, Motorbike, Payment, Rental, FeeQuote |
| At least 2 composition or aggregation | `Rental` has a `Customer` and a `Motorbike` (aggregation: they exist without the rental) and owns its `List<Payment>` (composition) and its `FeeQuote` |
| Constructors, attributes, methods | Every class checks its data in the constructor (plate, price, name, phone, dates, amount) |
| At least 3 business operations | `createRental`, `returnMotorbike`, `recordPayment`, `calculateFee`, `getBalance`, `isMotorbikeAvailable`, `warnings` |
| One operation with several entities | `RentalService.createRental(customer, bike, start, end)` |
| At least 1 business rule | Many (see below) |
| At least 5 tests: normal, invalid, boundary | 25 tests (normal, invalid and boundary cases in every group) |

Method names are the ones of the first version: `createRental(customer, bike, start, end)`,
`returnMotorbike(rental)`, `recordPayment(rental, amount)`, `getBalance(rental)`,
`calculateFee(bike, start, end)`, `isMotorbikeAvailable(bike)`.
Money is in cents (int), so there is no rounding mistake: `1400` = $14.00.

## Milestone 1 acceptance criteria

| Story | Criteria | Done |
|---|---|---|
| US-1 Motorbikes | add, edit, view | Motorbike List (tap a bike to edit) + `MotorbikeService.add / update / list` |
| | reject missing info, duplicate plate, invalid price | `Motorbike.normalizePlate`, price check, `_checkPlateIsFree` |
| | active rental: cannot rent again | `createRental` -> StateError "Motorbike is already rented" |
| US-2 Customers | add, edit, search by name or phone | Customer List (tap to edit) + `CustomerService.add / update / search` |
| | reject missing name or phone | `Customer.normalizeName / normalizePhone` |
| | rentals stay linked | `Rental.customer` is the same object, so an edit shows everywhere |
| US-3 Rentals | select customer, bike, dates | New Rental screen |
| | reject invalid dates, unavailable bikes | `FeeQuote` checks, `isMotorbikeAvailable` |
| | calculate fees, show active and completed | `FeeQuote`, Rentals tabs Active / Completed |
| US-4 Payments, returns | record payment, update balance, reject invalid amount | `recordPayment`, `getBalance` |
| | return completes the rental, bike available | `returnMotorbike` |
| | no duplicate return, keep history | StateError "Rental already returned", payment history on Rental Detail |
| Use cases | View Rental History, View Dashboard, Check Availability | Rentals tab Completed, Home, filter chips |
| "Data stored locally on the device" | | `ShopSnapshot` + `SharedPrefsStore` (saved after every change) |

## Teacher feedback on Milestone 2, and the fix

| Comment | Fix |
|---|---|
| Model simple, lacks details and rules | Bike types, statuses, validation in every class, `FeeQuote`, `RentalStatus`, `PaymentMethod` |
| Service: more rules (total fee / moto type) | Fee depends on days, long-rental discount, bike type (minimum days, late fee rate) |
| Warnings on late payment | `RentalService.warnings()`: late return, late payment, due soon |
| Flow bug: return without payment | `Rental.markReturned` refuses while balance > 0. Return button is disabled until $0.00 |

## Fee rules

1. days = end date - start date (26 Nov to 29 Nov = 3 days). Same day = 1 day.
2. rental fee = days x daily price
3. discount = 10% from 7 days, 20% from 30 days (rounded to the nearest cent)
4. late fee per day = daily price x 1.5 (scooter, manual) or x 2 (big bike)
5. total fee = rental fee - discount + late fee. Balance = total fee - paid.
6. Big bike: minimum 2 days. Maximum 365 days for any bike.
7. Returning early: no refund.
8. The customer pays the **full balance** in one payment (owner's rule, no partial payment).

## Which error, and why

| Error | Meaning | Examples |
|---|---|---|
| `ArgumentError` | the **input** is wrong, change it and it works | empty plate, price 0, bad phone, end before start, amount 0, amount not equal to the full balance, duplicate plate or phone |
| `StateError` | input is fine, but the **object is in the wrong state** | bike already rented, rental already returned, return before paying, pay a fully paid rental |

## Other rules

- Plate and phone are unique (also when editing; keeping your own value is fine).
- A rental is created only if every rule passes. If one fails, nothing changes (the bike stays available).
- Editing a bike or customer: all values are checked first, so nothing changes if one is wrong.
- An old rental keeps the price and type of the day it was created (`FeeQuote`), so changing a bike price later does not change old rentals.
- A rental is paid again only if new late days make a new balance (paid in full again).
- Dates are whole days (hours are ignored), so time zones cannot change the fee.
- `Clock` is passed to the service, so tests can set "today".
- Confirm popup before Save Payment and before Return.

## Saving on the device

- `ShopSnapshot` (pure Dart, tested) turns customers, motorbikes, rentals and payments into one JSON text and back.
- `SharedPrefsStore` keeps that text on the device (phone storage, or browser storage in Chrome).
- The Flutter screens call `AppServices.save()` after each change; the app loads the data at start.
- If the saved text is damaged, the app starts with a clean shop. Loading changes nothing if the text is wrong (checked first).
- The status "rented" is not saved. It is rebuilt from the active rentals.

## Limits (say them before the jury asks)

- A bike is "rented" from creation until return. No future booking calendar.
- No refund for early return. No deposit. No instalments (by the owner's rule).
- One device, one user. No cloud, no login.

## Run

```
flutter pub get
flutter test
flutter run
```
25 tests (24 service + 1 app): money, models, duplicate phone and plate, fees, late fee, creating rentals, payments, returns, warnings, saving and loading, and the app start.

## Questions the jury may ask

- **Why cents and not double?** 0.1 + 0.2 is not 0.3 in a double. Cents are int, always exact.
- **Why does the rental keep a FeeQuote?** If the owner changes a price later, old rentals keep the fee that was agreed.
- **Why is the rule in the model and not only in the service?** The model protects itself: no screen or service can pay too much or return an unpaid rental, even by mistake.
- **Where is "return without payment" blocked?** `Rental.markReturned`, tested in `return WITHOUT payment is blocked`.
- **Why no partial payment?** The owner wants the customer to pay the full price. The rule is in the model.
- **What is aggregation here?** The rental uses a customer and a motorbike that live on their own. **Composition?** The payments and the fee quote belong to the rental.
- **How is data kept after closing the app?** JSON text in shared_preferences, saved after each change, loaded at start.
- **How do you know the late fee is right?** Scooter $8.00, 2 days late = 2 x $12.00 = $24.00 (test `scooter: 2 days late`).
