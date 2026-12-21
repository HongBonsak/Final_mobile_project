# MotoRent (Flutter)

Simple app for the shop owner: motorbikes, customers, rentals, payments, returns.
Colored UI with only 4 colors (navy, sky blue, ice blue, amber). No extra packages (only Flutter). Data is in memory.

## Run it

1. Install Flutter, then in a terminal:
   ```
   flutter create moto_rent
   cd moto_rent
   ```
2. Delete `lib/main.dart` and `test/widget_test.dart` made by Flutter.
3. Copy the `lib/` and `test/` folders of this zip into the `moto_rent` folder (keep your own `pubspec.yaml`, the name must stay `moto_rent`).
4. Run:
   ```
   flutter pub add shared_preferences     # saves the data on the device
   flutter pub get
   flutter test          # 24 service tests + 1 app test
   flutter run           # or: flutter run -d chrome --web-port=5000
   ```
5. The first time, the app has sample data (like the wireframes). For an empty shop set `useDemoData = false` in `lib/main.dart`.
6. The data is saved on the device after every change. In Chrome use the same `--web-port` every time, because the browser keeps the data per port. To start again: clear the site data in Chrome (or uninstall the app on a phone).

## Folders (layered architecture)

```
lib/
├── model/      one object and its rules (Motorbike, Customer, Rental, Payment, FeeQuote, RentalWarning)
├── service/    rules between objects (CustomerService, MotorbikeService, RentalService, PaymentService)
├── screens/    one file per screen, with its own section widgets
├── app_services.dart   one place that holds the services (and the demo data)
├── navigation.dart     bottom bar: goToTab
└── main.dart
```
Screens never contain business rules. They call a service and show the result or the error text.

## Widget trees (these match the code, use them for Part 2)

```
HomeScreen
├── AppBar  (title: "MotoRent")
├── WarningSection
├── OverviewSection → StatCard (x5: Available, Rented, Active, Unpaid, Collected today)
├── AppButton  ("+ New Rental")
├── ActiveRentalsSection → RentalTile → StatusBadge  (or EmptyState)
└── AppBottomNavigation  (currentIndex: 0)

MotorbikeListScreen
├── AppBar  (title: "Motorbikes")
├── StatusFilterSection → FilterChip (All, Available, Rented)
├── ListView → MotorbikeTile → StatusBadge  (tap = edit, or EmptyState)
├── AddFab
└── AppBottomNavigation  (currentIndex: 1)

MotorbikeFormScreen
├── AppBar  (title: "Add Motorbike" or "Edit Motorbike")
├── MotorbikeForm → AppTextField (Plate number), AppDropdown (Type), AppTextField (Daily price)
├── ErrorMessage
└── AppButton  ("Save")

CustomerListScreen
├── AppBar  (title: "Customers")
├── AppTextField  (search name or phone)
├── ListView → CustomerTile  (tap = edit, or EmptyState)
├── AddFab
└── AppBottomNavigation  (currentIndex: 2)

CustomerFormScreen
├── AppBar  (title: "Add Customer" or "Edit Customer")
├── CustomerForm → AppTextField (Name), AppTextField (Phone number)
├── ErrorMessage
└── AppButton  ("Save")

RentalListScreen
├── AppBar  (title: "Rentals")
├── RentalTabBar  ("Active", "Completed")
├── ListView → RentalTile → StatusBadge  (or EmptyState)
├── AddFab
└── AppBottomNavigation  (currentIndex: 3)

RentalFormScreen
├── AppBar  (title: "New Rental")
├── AppDropdown (Customer), AppDropdown (Motorbike)
├── DateField (Start date), DateField (End date)
├── TotalFeeBox
├── ErrorMessage
└── AppButton  ("Create Rental")

RentalDetailScreen
├── AppBar  (title: "Rental R1")
├── WarningSection
├── RentalInfoSection → StatusBadge
├── PaymentSummarySection
├── PaymentHistorySection
├── PaymentEntrySection → AppDropdown (Payment method), AppButton (Save Payment), AppButton (Return Motorbike)
└── ErrorMessage
```

## Reusable widgets (lib/screens/common.dart)

| Widget | Used in | Parameters |
|---|---|---|
| AppButton | Home, Motorbike Form, Customer Form, Rental Form, Rental Detail | label, onPressed, isOutlined |
| AppTextField | Motorbike Form, Customer Form, Customer List | label, hintText, controller, keyboardType, onChanged, prefixIcon |
| AppDropdown | Motorbike Form, Rental Form, Rental Detail | label, value, items, itemLabel, onChanged, hintText |
| AppBottomNavigation | Home, Motorbike List, Customer List, Rental List | currentIndex, onTabSelected |
| AddFab | Motorbike List, Customer List, Rental List | onPressed |
| AppTile | Motorbike List, Customer List, Home, Rental List (inside MotorbikeTile, CustomerTile, RentalTile) | title, subtitle, icon, trailing, onTap |
| RentalTile | Home, Rental List | customerName, bikePlate, period, badgeLabel, badgeType, onTap |
| StatusBadge | Motorbike List, Home, Rental List, Rental Detail | label, type (success, warning, danger, info, neutral) |
| EmptyState | Home, Motorbike List, Customer List, Rental List | icon, message |
| ErrorMessage | Motorbike Form, Customer Form, Rental Form, Rental Detail | message |
| WarningSection | Home, Rental Detail | warnings |

Two helper functions (not widgets) are shared too: `showConfirmDialog` (Rental Detail: before Save Payment and Return) and `showAppSnackBar` (after saving).

`DateField` is used twice but only on Rental Form, so it is not in the table (teacher: 2 or more screens).

## Wireframe -> code

| Wireframe | Screen file |
|---|---|
| HomeScreen | screens/home_screen.dart |
| MotorbikeListScreen / MotorbikeFormScreen | screens/motorbike_list_screen.dart / motorbike_form_screen.dart |
| CustomerListScreen / CustomerFormScreen | screens/customer_list_screen.dart / customer_form_screen.dart |
| RentalListScreen / RentalFormScreen / RentalDetailScreen | screens/rental_list_screen.dart / rental_form_screen.dart / rental_detail_screen.dart |

## Colors (only 4)

| Color | Hex | Where |
|---|---|---|
| Navy | 1B3A6B | app bar, buttons, bottom bar, text |
| Sky blue | 9CC3F5 | page background |
| Ice blue | EAF2FF | cards and input fields |
| Amber | FFC145 | + button, selected tab, warnings, errors, "Due" |

To change the look, edit `lib/main.dart` only (4 lines).

## Rules in the app (see DEFENSE_NOTES.md for the full list)

- Fee = days x daily price, 10% off from 7 days, 20% off from 30 days. Big bike: minimum 2 days.
- Late fee per day: 1.5x daily price (scooter, manual), 2x (big bike).
- The customer pays the full balance in one payment. The amount field is fixed to the balance.
- Return Motorbike only works when the balance is 0 (button is disabled before that).
- Warnings (Home and Rental Detail): late return, late payment, due soon.
- Motorbikes and customers can be edited (tap them in the list). Old rentals keep their own price.
- Everything is saved on the device and loaded when the app starts.
- Before Save Payment and Return, a confirm popup asks "are you sure?" (no mistake by one tap).
- Rental Detail shows the list of payments received. Home shows "Collected today".
- Late rentals show "2 days late" under the customer name.

## Quick demo for the jury

1. Home: unpaid balance, warning "ends tomorrow and unpaid".
2. Open Sokha's rental: Return is disabled, "Pay the full balance...". Tap Save Payment. Balance is $0.00.
3. Tap Return Motorbike. Bikes tab: the bike is Available again.
4. Rentals tab, "+" : try a rented bike (not in the list), end date before start date (red error text), a 7+ day rental (discount shows in Total fee).
