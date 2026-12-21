import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'rental_detail_screen.dart';
import 'rental_form_screen.dart';

class RentalListScreen extends StatefulWidget {
  const RentalListScreen({super.key});

  @override
  State<RentalListScreen> createState() => _RentalListScreenState();
}

class _RentalListScreenState extends State<RentalListScreen> {
  final AppServices services = AppServices.instance;
  int _tab = 0; // 0 = Active, 1 = Completed

  Future<void> _openForm() async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (context) => const RentalFormScreen()),
    );
    if (!mounted) return;
    setState(() {});
    if (message != null) showAppSnackBar(context, message);
  }

  Future<void> _openRental(Rental rental) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => RentalDetailScreen(rental: rental),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final rentals = services.rentals.rentals(
      status: _tab == 0 ? RentalStatus.active : RentalStatus.returned,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Rentals')),
      body: Column(
        children: [
          RentalTabBar(
            selectedIndex: _tab,
            onSelected: (index) => setState(() => _tab = index),
          ),
          Expanded(
            child: rentals.isEmpty
                ? const EmptyState(icon: Icons.receipt_long, message: 'No rentals')
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final rental in rentals)
                        RentalTile(
                          customerName: rental.customer.name,
                          bikePlate: rental.motorbike.plateNumber,
                          period: services.periodOf(rental),
                          badgeLabel: services.badgeLabelOf(rental),
                          badgeType: services.badgeTypeOf(rental),
                          onTap: () => _openRental(rental),
                        ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: AddFab(onPressed: _openForm),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 3,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}

/// The two tabs: Active and Completed.
class RentalTabBar extends StatelessWidget {
  const RentalTabBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  Widget _tab(String label, int index) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onSelected(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.accent : AppColors.background,
                width: isSelected ? 3 : 1,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: AppColors.text,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [_tab('Active', 0), _tab('Completed', 1)]);
  }
}
