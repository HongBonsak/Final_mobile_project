import 'package:flutter/material.dart';
import '../main.dart';
import '../model/helpers.dart';
import '../model/rental.dart';
import 'customer_list_screen.dart';
import 'motorbike_list_screen.dart';
import 'rental_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Opens New Rental page, waits until it closes, then refreshes counts/list.
  Future<void> openNewRental() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const RentalFormScreen()),
    );
    setState(() {});
  }

  // Returns a bike and refreshes the screen.
  void returnBike(Rental rental) {
    setState(() {
      rentalService.returnMotorbike(rental);
    });
  }

  // Switches between the 3 bottom tabs: 0 = Home, 1 = Bikes, 2 = Customers.
  void goToTab(int index) {
    if (index == 1) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MotorbikeListScreen()),
      );
    } else if (index == 2) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const CustomerListScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = rentalService.activeRentals;

    return Scaffold(
      appBar: AppBar(title: const Text('MotoRent')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Two count cards: Available and Rented.
          Row(
            children: [
              Expanded(
                child: Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('Available', style: TextStyle(color: Colors.white70)),
                        Text(
                          '${motorbikeService.available.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text('Rented'),
                        Text(
                          '${motorbikeService.rented.length}',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 2. Button to create a new rental.
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: openNewRental,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('+ New Rental'),
            ),
          ),
          const SizedBox(height: 20),

          // 3. List of active rentals.
          const Text(
            'Active Rentals',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (active.isEmpty) const Text('No active rentals'),

          for (final rental in active)
            Card(
              color: AppColors.surface,
              child: ListTile(
                title: Text(
                  rental.customer.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${rental.motorbike.plateNumber} | ${formatMoney(rental.totalFee)}',
                ),
                trailing: ElevatedButton(
                  onPressed: () {
                    returnBike(rental);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.text,
                  ),
                  child: const Text('Return'),
                ),
              ),
            ),
        ],
      ),
      // Bottom tab bar (tab 0 = Home).
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.primary,
        currentIndex: 0,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.surface,
        onTap: goToTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.two_wheeler), label: 'Bikes'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Customers'),
        ],
      ),
    );
  }
}
