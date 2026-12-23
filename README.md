# MotoRent Code Explanation

This document explains every Dart file inside `lib/`, line by line. The app is a small Flutter motorbike rental application.

## Application Structure

```text
lib/
├── main.dart
├── app_services.dart
├── moto_rent.dart
├── navigation.dart
├── model/
│   ├── customer.dart
│   ├── helpers.dart
│   ├── motorbike.dart
│   └── rental.dart
├── service/
│   ├── customer_service.dart
│   ├── motorbike_service.dart
│   └── rental_service.dart
└── screens/
    ├── common.dart
    ├── home_screen.dart
    ├── customer_list_screen.dart
    ├── motorbike_list_screen.dart
    └── rental_form_screen.dart
```

The app uses three layers:

1. **Models** store data and simple object rules.
2. **Services** manage lists and business operations.
3. **Screens** display widgets and call services.

Data is kept only in memory. Restarting the app resets the app to demo data.

---

# 1. `lib/main.dart`

```dart
import 'package:flutter/material.dart';
```

Imports Flutter UI classes such as `Widget`, `Scaffold`, `ThemeData`, `AppBar`, icons, and colors.

```dart
import 'app_services.dart';
import 'screens/home_screen.dart';
```

Imports the shared application services and the first screen.

## `main()`

```dart
void main() {
  AppServices.instance.loadDemoData();
  runApp(const MotoRentApp());
}
```

- `main()` is the application entry point.
- `AppServices.instance` selects the only application-wide `AppServices` instance.
- `loadDemoData()` creates the initial customer, motorbikes, and rental.
- `runApp()` starts Flutter and places `MotoRentApp` at the root of the widget tree.

## `MotoRentApp`

```dart
class MotoRentApp extends StatelessWidget
```

This widget has no changing internal state.

```dart
const MotoRentApp({super.key});
```

Creates a constant widget constructor. `key` is optional and lets Flutter identify widgets.

```dart
@override
Widget build(BuildContext context)
```

`build()` describes the widget tree for this widget. `BuildContext` gives access to widget location and inherited app resources.

```dart
return MaterialApp(
  title: 'MotoRent',
  debugShowCheckedModeBanner: false,
```

- `MaterialApp` provides Material UI behavior, navigation, and theme support.
- `title` names the app.
- `debugShowCheckedModeBanner: false` hides the red debug banner.

```dart
theme: ThemeData(
  useMaterial3: true,
```

Enables Material 3 widgets and styling.

```dart
colorScheme: const ColorScheme.light(
  primary: AppColors.primary,
  onPrimary: Colors.white,
  surface: AppColors.surface,
  onSurface: AppColors.text,
),
```

Defines the main application colors:

- `primary`: main dark blue color
- `onPrimary`: text displayed over primary areas
- `surface`: card and surface color
- `onSurface`: text displayed over surfaces

```dart
scaffoldBackgroundColor: AppColors.background,
```

Sets the default page background.

```dart
appBarTheme: const AppBarTheme(
  backgroundColor: AppColors.primary,
  foregroundColor: Colors.white,
  elevation: 0,
),
```

Makes app bars dark blue, white, and without a shadow.

```dart
home: const HomeScreen(),
```

Makes `HomeScreen` the first screen.

## `AppColors`

```dart
class AppColors {
  static const Color primary = Color(0xFF1B3A6B);
```

`static` means the value belongs to the class rather than an instance.

`const` means the value cannot change.

`0xFF1B3A6B` is an ARGB hex color:

- `FF`: fully opaque
- `1B3A6B`: red-green-blue values

The remaining colors are:

- `background`: `#9CC3F5`, light blue
- `surface`: `#EAF2FF`, pale blue
- `accent`: `#FFC145`, yellow
- `text`: `#1B3A6B`, dark blue

---

# 2. `lib/app_services.dart`

```dart
import 'package:moto_rent/moto_rent.dart';
```

Imports all exported models and services from `moto_rent.dart`.

```dart
class AppServices {
  AppServices._();
```

The constructor is private because it begins with `_`. Outside code cannot directly execute `AppServices()`.

```dart
static final AppServices instance = AppServices._();
```

Creates one global singleton instance.

Only one shared collection of services exists for the entire app.

```dart
final CustomerService customers = CustomerService();
final MotorbikeService motorbikes = MotorbikeService();
late final RentalService rentals =
    RentalService(motorbikes: motorbikes);
```

Creates the three services:

- `customers` stores customers
- `motorbikes` stores motorbikes
- `rentals` stores rentals

`late final` means `rentals` is created when first used. It receives `motorbikes` because changing a bike's rental status is part of rental operations.

## `loadDemoData()`

```dart
void loadDemoData() {
```

Creates initial sample data.

```dart
if (customers.all.isNotEmpty || motorbikes.all.isNotEmpty) {
  return;
}
```

Prevents demo data from being loaded twice. If the app has customers or motorbikes already, it exits.

```dart
final sokha = customers.add(
  name: 'Sokha',
  phone: '012345678',
);
```

Creates a customer and stores the result in `sokha`.

```dart
final bike1 = motorbikes.add(
  plateNumber: '1A-1234',
  dailyPrice: 8.0,
);
motorbikes.add(
  plateNumber: '2B-5678',
  dailyPrice: 10.0,
);
```

Creates two motorbikes:

- `bike1` is retained because it is rented below.
- The second bike is ignored after creation.

```dart
final today = DateTime.now();
```

Gets the current date and time.

```dart
rentals.createRental(
  sokha,
  bike1,
  today,
  today.add(const Duration(days: 3)),
);
```

Creates one active three-day rental. This also changes `bike1.status` to rented.

---

# 3. `lib/moto_rent.dart`

```dart
library moto_rent;
```

Declares a package library named `moto_rent`.

```dart
export 'model/customer.dart';
export 'model/helpers.dart';
export 'model/motorbike.dart';
export 'model/rental.dart';
export 'service/customer_service.dart';
export 'service/motorbike_service.dart';
export 'service/rental_service.dart';
```

These export statements let another Dart file import:

```dart
import 'package:moto_rent/moto_rent.dart';
```

Then access every exported model and service directly.

---

# 4. `lib/navigation.dart`

```dart
void goToTab(BuildContext context, int index)
```

This function changes the visible main screen:

- `0` means Home
- `1` means Bikes
- `2` means Customers

```dart
Widget screen;
```

Declares a variable that will contain a widget. It is not assigned an initial value yet.

```dart
if (index == 0) {
  screen = const HomeScreen();
} else if (index == 1) {
  screen = const MotorbikeListScreen();
} else {
  screen = const CustomerListScreen();
}
```

Chooses the screen.

Any index other than `0` or `1` defaults to Customers. The bottom navigation currently only sends valid indexes.

```dart
Navigator.of(context).pushReplacement(
  MaterialPageRoute(builder: (context) => screen),
);
```

- `pushReplacement()` replaces the current route.
- `MaterialPageRoute` creates the new screen route.
- `builder` returns the selected screen.

The previous tab screen is removed from the navigation stack instead of being stacked above older screens.

---

# 5. `lib/model/customer.dart`

```dart
class Customer
```

Defines the customer data model.

```dart
final String id;
final String name;
final String phone;
```

Each customer has an ID, name, and phone number.

`final` means these values cannot be changed after the customer object is created.

```dart
Customer({
  required this.id,
  required this.name,
  required this.phone,
});
```

The constructor requires all three values.

Example:

```dart
Customer(
  id: 'C1',
  name: 'Sokha',
  phone: '012345678',
);
```

---

# 6. `lib/model/motorbike.dart`

```dart
enum MotorbikeStatus { available, rented }
```

Defines a motorbike status enum.

The status can only be:

- `MotorbikeStatus.available`
- `MotorbikeStatus.rented`

This prevents random status strings such being used.

```dart
class Motorbike {
  final String id;
  final String plateNumber;
  final double dailyPrice;
  MotorbikeStatus status;
```

- `id` is final.
- `plateNumber` is final.
- `dailyPrice` is final.
- `status` is not final because its state must change.

```dart
Motorbike({
  required this.id,
  required this.plateNumber,
  required this.dailyPrice,
  this.status = MotorbikeStatus.available,
});
```

The constructor requires ID, plate number, and price. Status defaults to available.

```dart
bool get isAvailable {
  return status == MotorbikeStatus.available;
}
```

`isAvailable` is a computed getter.

It does not store its own value. It compares the current status every time the getter is used.

---

# 7. `lib/model/rental.dart`

```dart
import 'customer.dart';
import 'motorbike.dart';
```

Imports the customer and motorbike models needed by `Rental`.

```dart
class Rental {
  final String id;
  final Customer customer;
  final Motorbike motorbike;
  final DateTime startDate;
  final DateTime endDate;
  bool isReturned;
```

A rental stores references to the customer and motorbike objects. It does not copy the objects.

`isReturned` is mutable because a return changes this value.

```dart
Rental({
  required this.id,
  required this.customer,
  required this.motorbike,
  required this.startDate,
  required this.endDate,
  this.isReturned = false,
});
```

Every rental starts active because `isReturned` is `false` by default.

## `rentalDays`

```dart
int get rentalDays {
  int days = endDate.difference(startDate).inDays;
```

Subtracts the start date from the end date and converts the resulting duration to whole days.

```dart
  if (days < 1) {
    return 1;
  }
  return days;
}
```

Ensures the minimum rental length is one day.

## `totalFee`

```dart
double get totalFee {
  return rentalDays * motorbike.dailyPrice;
}
```

Calculates:

```text
number of rental days × daily price
```

If a bike costs `$8` per day and the rental lasts three days, the result is `$24`.

---

# 8. `lib/model/helpers.dart`

## `formatDate()`

```dart
String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}
```

Creates a date in `day/month/year` format.

For example:

```text
23/12/2026
```

## `formatMoney()`

```dart
String formatMoney(double amount) {
  return '\$${amount.toStringAsFixed(2)}';
}
```

- `toStringAsFixed(2)` gives exactly two decimal places.
- `\$` produces a dollar sign.

For example:

```text
8.0 → $8.00
24.0 → $24.00
```

---

# 9. `lib/service/customer_service.dart`

```dart
final List<Customer> _customers = [];
```

Creates a private in-memory list of customers.

The leading underscore `_customers` prevents direct access from outside this library file.

## `all`

```dart
List<Customer> get all {
  return List.unmodifiable(_customers);
}
```

Returns every customer but prevents outside code from changing the returned list.

The original `_customers` list can still be changed through service methods.

## `add()`

```dart
Customer add({
  required String name,
  required String phone,
})
```

Adds a customer using a name and phone.

```dart
String cleanName = name.trim();
String cleanPhone = phone.trim();
```

Removes leading and trailing whitespace.

```dart
if (cleanName.isEmpty || cleanPhone.isEmpty) {
  throw ArgumentError('Name and phone are required');
}
```

Rejects missing name or phone input.

`ArgumentError` means the caller passed invalid arguments.

```dart
final customer = Customer(
  id: 'C${_customers.length + 1}',
  name: cleanName,
  phone: cleanPhone,
);
```

Creates the customer:

- First customer: `C1`
- Second customer: `C2`

```dart
_customers.add(customer);
return customer;
```

Adds it to the list and returns the created object.

---

# 10. `lib/service/motorbike_service.dart`

```dart
final List<Motorbike> _motorbikes = [];
```

Stores all motorbikes in memory.

## `all`

```dart
List<Motorbike> get all {
  return List.unmodifiable(_motorbikes);
}
```

Returns the complete bike list as read-only.

## `available`

```dart
List<Motorbike> get available {
  List<Motorbike> result = [];
  for (final bike in _motorbikes) {
    if (bike.isAvailable) {
      result.add(bike);
    }
  }
  return result;
}
```

Creates a new list containing only available bikes.

It does not modify `_motorbikes`.

## `rented`

```dart
List<Motorbike> get rented {
  List<Motorbike> result = [];
  for (final bike in _motorbikes) {
    if (!bike.isAvailable) {
      result.add(bike);
    }
  }
  return result;
}
```

Creates a new list containing only rented bikes.

## `add()`

```dart
Motorbike add({
  required String plateNumber,
  required double dailyPrice,
})
```

Adds a motorbike.

```dart
String cleanPlate = plateNumber.trim().toUpperCase();
```

Removes whitespace and uppercases the plate.

For example, `3c-9012` becomes `3C-9012`.

```dart
if (cleanPlate.isEmpty) {
  throw ArgumentError('Plate number is required');
}
if (dailyPrice <= 0) {
  throw ArgumentError(
    'Daily price must be greater than 0',
  );
}
```

Rejects an empty plate or invalid price.

```dart
final bike = Motorbike(
  id: 'M${_motorbikes.length + 1}',
  plateNumber: cleanPlate,
  dailyPrice: dailyPrice,
);
```

Creates the bike with an ID such as `M1` or `M2`.

```dart
_motorbikes.add(bike);
return bike;
```

Adds and returns the bike.

---

# 11. `lib/service/rental_service.dart`

```dart
class RentalService {
  final MotorbikeService motorbikes;
```

Stores a reference to `MotorbikeService` for bike availability changes.

```dart
final List<Rental> _rentals = [];
```

Stores all rentals in memory.

```dart
RentalService({required this.motorbikes});
```

Requires the motorbike service when constructing `RentalService`.

## `all`

```dart
List<Rental> get all {
  return List.unmodifiable(_rentals);
}
```

Returns every rental as read-only.

## `activeRentals`

```dart
List<Rental> get activeRentals {
  List<Rental> result = [];
  for (final rental in _rentals) {
    if (!rental.isReturned) {
      result.add(rental);
    }
  }
  return result;
}
```

Returns rentals that have not been returned.

## `createRental()`

```dart
Rental createRental(
  Customer customer,
  Motorbike bike,
  DateTime startDate,
  DateTime endDate,
) {
```

Creates a rental by combining a customer, bike, and date range.

```dart
if (!bike.isAvailable) {
  throw StateError('Motorbike is already rented');
}
```

Rejects a bike whose status is rented.

`StateError` means valid input was given but the object is in a wrong state.

```dart
if (endDate.isBefore(startDate)) {
  throw ArgumentError(
    'End date cannot be before start date',
  );
}
```

Rejects an invalid date range.

```dart
final rental = Rental(
  id: 'R${_rentals.length + 1}',
  customer: customer,
  motorbike: bike,
  startDate: startDate,
  endDate: endDate,
);
```

Creates rental `R1`, `R2`, and so on.

```dart
bike.status = MotorbikeStatus.rented;
_rentals.add(rental);
return rental;
```

- Marks the bike as rented.
- Adds the rental.
- Returns the new rental object.

## `returnMotorbike()`

```dart
void returnMotorbike(Rental rental) {
  rental.isReturned = true;
  rental.motorbike.status = MotorbikeStatus.available;
}
```

Completes the rental by marking it returned and making the bike available again.

---

# 12. `lib/screens/common.dart`

## `AddFab`

```dart
class AddFab extends StatelessWidget
```

A reusable floating add button.

```dart
final VoidCallback onPressed;
```

`VoidCallback` is a function with no parameters and no return value.

```dart
return FloatingActionButton(
  onPressed: onPressed,
  backgroundColor: AppColors.accent,
  foregroundColor: AppColors.text,
  shape: const CircleBorder(),
  child: const Icon(Icons.add),
);
```

- Uses the amber accent color.
- Uses dark text and icon color.
- Has a circular shape.
- Displays the plus icon.

## `AppBottomNavigation`

```dart
final int currentIndex;
final ValueChanged<int> onTabSelected;
```

- `currentIndex` is the selected tab.
- `ValueChanged<int>` is a function that receives a selected integer.

```dart
BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  backgroundColor: AppColors.primary,
  currentIndex: currentIndex,
  selectedItemColor: AppColors.accent,
  unselectedItemColor: AppColors.surface,
  onTap: onTabSelected,
```

- Uses fixed three-item navigation.
- Sets selected and unselected tab colors.
- Sends tapped tab numbers to `onTabSelected`.

The three items are:

```text
Home
Bikes
Customers
```

## `AppButton`

```dart
class AppButton extends StatelessWidget
```

A reusable full-width button.

```dart
final String label;
final VoidCallback? onPressed;
```

The callback can be `null`, which disables the button.

```dart
SizedBox(
  width: double.infinity,
  height: 48,
```

Makes the button fill the available width and have a height of 48 pixels.

```dart
ElevatedButton(
  onPressed: onPressed,
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
  ),
  child: Text(label),
)
```

Creates a dark-blue elevated button with white text.

## `StatusBadge`

```dart
final String label;
final Color color;
final Color textColor;
```

Stores the text and colors for a status pill.

```dart
Container(
  padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 4,
  ),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(
    label,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.bold,
      color: textColor,
    ),
  ),
)
```

The container creates a rounded colored badge around text.

---

# 13. `lib/screens/home_screen.dart`

## `HomeScreen`

```dart
class HomeScreen extends StatefulWidget
```

This screen is stateful because rentals and bike counts change.

```dart
class _HomeScreenState extends State<HomeScreen> {
  final AppServices services = AppServices.instance;
```

`_HomeScreenState` stores the private state. The state uses the shared `AppServices.instance`.

## `_openNewRental()`

```dart
Future<void> _openNewRental() async
```

Returns a future because the function waits for a screen to close.

```dart
await Navigator.of(context).push(
  MaterialPageRoute(
    builder: (context) => const RentalFormScreen(),
  ),
);
setState(() {});
```

- Opens `RentalFormScreen`.
- Waits until the user closes it.
- Calls `setState()` to rebuild Home and reflect a new rental.

## `_returnBike()`

```dart
void _returnBike(Rental rental) {
  setState(() {
    services.rentals.returnMotorbike(rental);
  });
```

Calls the rental service and rebuilds the screen.

```dart
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Bike returned & paid'),
    ),
  );
}
```

Displays a temporary message at the bottom.

## `_buildStatCard()`

```dart
Widget _buildStatCard(
  String label,
  int value,
  bool isDark,
) {
```

Creates a reusable card with a label, number, and dark/light appearance.

```dart
Color bgColor = isDark
    ? AppColors.primary
    : AppColors.surface;
```

Chooses the background using a conditional expression.

```dart
return Expanded(
```

The card fills half of its parent row because `Expanded` is used.

```dart
Text(label)
Text('$value')
```

Displays the label and converts the integer to text.

## `build()`

```dart
final active = services.rentals.activeRentals;
```

Reads the currently active rentals.

```dart
Scaffold(
  appBar: AppBar(title: const Text('MotoRent')),
```

Creates the page with the MotoRent app bar.

```dart
body: ListView(
  padding: const EdgeInsets.all(16),
```

Creates a scrollable page with 16 pixels of padding.

```dart
Row(
  children: [
    _buildStatCard(
      'Available Bikes',
      services.motorbikes.available.length,
      true,
    ),
```

Displays the number of available bikes in a dark card.

```dart
    _buildStatCard(
      'Rented Bikes',
      services.motorbikes.rented.length,
      false,
    ),
```

Displays the number of rented bikes in a light card.

```dart
AppButton(
  label: '+ New Rental',
  onPressed: _openNewRental,
),
```

Creates the rental button.

```dart
if (active.isEmpty)
  const Padding(
    padding: EdgeInsets.all(24),
    child: Center(
      child: Text('No active rentals'),
    ),
  ),
```

Shows an empty message when no active rental exists.

```dart
for (final rental in active)
  Card(
```

Creates one card for each active rental.

The card title is the customer name:

```dart
title: Text(rental.customer.name)
```

The subtitle combines:

- Motorbike plate number
- Start date
- End date
- Total fee

The Return button calls `_returnBike(rental)`:

```dart
onPressed: () => _returnBike(rental)
```

The bottom navigation is set to index `0`, meaning Home.

---

# 14. `lib/screens/customer_list_screen.dart`

```dart
class CustomerListScreen extends StatefulWidget
```

The screen is stateful because adding a customer changes the list.

```dart
final AppServices services = AppServices.instance;
```

Uses the shared services singleton.

## `_showAddCustomerDialog()`

```dart
final nameController = TextEditingController();
final phoneController = TextEditingController();
```

Creates text controllers that read and manage text field values.

```dart
showDialog(
  context: context,
  builder: (context) {
    return AlertDialog(...);
  },
);
```

Displays a modal dialog.

Name and phone fields use `TextField`.

The phone field:

```dart
keyboardType: TextInputType.phone
```

Opens a phone-oriented keyboard.

Cancel closes the dialog:

```dart
Navigator.of(context).pop()
```

The Save callback checks both trimmed values:

```dart
nameController.text.trim().isNotEmpty &&
phoneController.text.trim().isNotEmpty
```

If valid:

```dart
setState(() {
  services.customers.add(
    name: nameController.text,
    phone: phoneController.text,
  );
});
Navigator.of(context).pop();
```

- Adds the customer.
- Rebuilds the customer list.
- Closes the dialog.

## `build()`

```dart
final customers = services.customers.all;
```

Reads all customers.

```dart
customers.isEmpty
    ? const Center(child: Text('No customers'))
    : ListView.builder(...)
```

Shows `No customers` or a scrollable list.

Each visible item:

- Reads `customers[index]`
- Displays a person icon
- Displays customer name
- Displays customer phone

The FAB uses `_showAddCustomerDialog()`.

Bottom navigation index `2` means Customers.

---

# 15. `lib/screens/motorbike_list_screen.dart`

## `_showAddBikeDialog()`

```dart
final plateController = TextEditingController();
final priceController = TextEditingController();
```

Creates separate controllers for plate and price.

The price field:

```dart
keyboardType: TextInputType.number
```

Requests a numeric keyboard.

Save logic:

```dart
double? price =
    double.tryParse(priceController.text.trim());
```

Attempts to convert entered text into a `double`.

- Valid number: returns a number
- Invalid text: returns `null`

```dart
if (
  plateController.text.trim().isNotEmpty &&
  price != null &&
  price > 0
) {
```

The plate must not be blank and price must be positive.

```dart
setState(() {
  services.motorbikes.add(
    plateNumber: plateController.text,
    dailyPrice: price,
  );
});
Navigator.of(context).pop();
```

Adds the bike, rebuilds the screen, and closes the dialog.

## `build()`

```dart
final bikes = services.motorbikes.all;
```

Reads all motorbikes.

The body shows `No motorbikes` or creates a card for every bike:

- Two-wheeler icon
- Plate number
- Daily price
- Status badge

```dart
bike.isAvailable ? 'Available' : 'Rented'
```

Chooses the status label.

```dart
bike.isAvailable
    ? AppColors.primary
    : AppColors.accent
```

Available bikes use dark blue. Rented bikes use amber.

The FAB opens the add-bike dialog.

Bottom navigation index `1` means Bikes.

---

# 16. `lib/screens/rental_form_screen.dart`

## State

```dart
Customer? _selectedCustomer;
Motorbike? _selectedBike;
```

Both values can initially be `null`.

```dart
DateTime _startDate = DateTime.now();
DateTime _endDate =
    DateTime.now().add(const Duration(days: 1));
String? _error;
```

- Start date defaults to today.
- End date defaults to tomorrow.
- `_error` stores an optional error message.

## `_days`

```dart
int get _days {
  int diff =
      _endDate.difference(_startDate).inDays;
  if (diff < 1) {
    return 1;
  }
  return diff;
}
```

Gets the rental length with a minimum of one day.

## `_pickDate()`

```dart
Future<void> _pickDate(bool isStart) async
```

If `isStart` is `true`, it updates the start date. Otherwise, it updates the end date.

```dart
final picked = await showDatePicker(
  context: context,
  initialDate: isStart
      ? _startDate
      : _endDate,
  firstDate: DateTime(2024),
  lastDate: DateTime(2030),
  initialEntryMode:
      DatePickerEntryMode.inputOnly,
);
```

Displays a text-only date picker. Its earliest date is 2024 and latest date is 2030.

```dart
if (picked == null) {
  return;
}
```

Does nothing if the user cancels.

```dart
setState(() {
  if (isStart) {
    _startDate = picked;
  } else {
    _endDate = picked;
  }
});
```

Updates the selected date and rebuilds the screen.

## `_create()`

```dart
if (
  _selectedCustomer == null ||
  _selectedBike == null
) {
  setState(() {
    _error =
        'Select a customer and a motorbike';
  });
  return;
}
```

Displays an error if a required selection is missing.

```dart
try {
  services.rentals.createRental(
    _selectedCustomer!,
    _selectedBike!,
    _startDate,
    _endDate,
  );
  Navigator.of(context).pop();
} catch (e) {
  setState(() {
    _error = e.toString();
  });
}
```

- `!` tells Dart that the selected values are not `null`.
- Calls `createRental()`.
- Closes the form after success.
- Captures service errors if rental creation fails.

## `build()`

```dart
final customers = services.customers.all;
final availableBikes =
    services.motorbikes.available;
```

Loads customers and only available motorbikes.

```dart
double total = 0.0;
if (_selectedBike != null) {
  total =
      _days * _selectedBike!.dailyPrice;
}
```

Calculates the preview fee after a bike is selected.

## Customer dropdown

```dart
DropdownButtonFormField<Customer>(
  value: _selectedCustomer,
```

Creates a dropdown specifically for `Customer` objects.

```dart
items: customers.map((customer) {
  return DropdownMenuItem(
    value: customer,
    child: Text(
      '${customer.name} (${customer.phone})',
    ),
  );
}).toList(),
```

Creates one dropdown item for each customer.

```dart
onChanged: (value) {
  setState(() {
    _selectedCustomer = value;
  });
},
```

Saves the selected customer.

## Motorbike dropdown

The dropdown uses `availableBikes`, so rented motorbikes cannot be selected.

The text for each bike contains:

- Plate number
- Daily price

Selecting a bike updates `_selectedBike`.

## Date fields

Each date is shown with:

- A calendar icon
- A formatted date
- A tap callback that opens `_pickDate()`

## Total

```dart
Text(
  'Total ($_days day(s)): ${formatMoney(total)}',
)
```

Displays the rental length and preview fee.

## Error message

```dart
if (_error != null)
  Text(
    _error!,
    style: const TextStyle(
      color: Colors.red,
      fontWeight: FontWeight.bold,
    ),
  )
```

Shows `_error` in red only when an error exists.

## Create button

```dart
AppButton(
  label: 'Create Rental',
  onPressed: _create,
)
```

Calls `_create()` when pressed.

---

# Complete App Flow

```text
main()
  ↓
loadDemoData()
  ↓
runApp(MotoRentApp)
  ↓
open HomeScreen
```

## Adding a customer

```text
Customer tab
  → tap add FAB
  → enter name and phone
  → Save
  → CustomerService.add()
  → setState()
  → rebuild customer list
```

## Adding a motorbike

```text
Bikes tab
  → tap add FAB
  → enter plate and price
  → Save
  → MotorbikeService.add()
  → setState()
  → rebuild motorbike list
```

## Creating a rental

```text
Home
  → tap New Rental
  → select customer
  → select available bike
  → select dates
  → preview fee
  → tap Create Rental
  → RentalService.createRental()
  → bike status becomes rented
  → rental is added
  → close form
  → rebuild Home
```

## Returning a motorbike

```text
Home active rental
  → tap Return
  → RentalService.returnMotorbike()
  → isReturned becomes true
  → bike status becomes available
  → rental disappears from active rentals
  → bike becomes available in other screens
```
