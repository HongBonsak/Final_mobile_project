import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'rental_detail_screen.dart';
import 'rental_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppServices services = AppServices.instance;

  Future<void> _openNewRental() async {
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
    return Scaffold(
      appBar: AppBar(title: const Text('MotoRent')),
            body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Today: ${formatDate(services.rentals.today)}',
            style: const TextStyle(color: AppColors.text),
          ),
          const SizedBox(height: 12),
          OverviewSection(
            overview: services.rentals.overview(),
            collectedTodayCents:
                services.payments.collectedOn(services.rentals.today),
          ),
          const SizedBox(height: 16),
          AppButton(label: '+ New Rental', onPressed: _openNewRental),
          const SizedBox(height: 24),
          ActiveRentalsSection(services: services, onOpen: _openRental),
          const SizedBox(height: 16),
          WarningSection(warnings: services.rentals.warnings()),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}

/// The four numbers at the top of Home.
class OverviewSection extends StatelessWidget {
  const OverviewSection({
    super.key,
    required this.overview,
    required this.collectedTodayCents,
  });

  final ShopOverview overview;
  final int collectedTodayCents;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Shop overview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Available Bikes',
                value: '${overview.availableBikes}',
                icon: Icons.check_circle_outline,
                color: AppColors.surface,
                background: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Rented Bikes',
                value: '${overview.rentedBikes}',
                icon: Icons.two_wheeler,
                color: AppColors.text,
                background: AppColors.surface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Active Rentals',
                value: '${overview.activeRentals}',
                icon: Icons.receipt_long,
                color: AppColors.text,
                background: AppColors.surface,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Unpaid Balance',
                value: formatCents(overview.unpaidBalanceCents),
                icon: Icons.payments_outlined,
                color: AppColors.text,
                background: AppColors.accent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Collected today',
                value: formatCents(collectedTodayCents),
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.surface,
                background: AppColors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

/// List of the rentals that are not returned yet.
class ActiveRentalsSection extends StatelessWidget {
  const ActiveRentalsSection({
    super.key,
    required this.services,
    required this.onOpen,
  });

  final AppServices services;
  final void Function(Rental rental) onOpen;

  @override
  Widget build(BuildContext context) {
    final rentals = services.rentals.rentals(status: RentalStatus.active);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Rentals',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (rentals.isEmpty)
          const EmptyState(icon: Icons.receipt_long, message: 'No active rentals'),
        for (final rental in rentals)
          RentalTile(
            customerName: rental.customer.name,
            bikePlate: rental.motorbike.plateNumber,
            period: services.periodOf(rental),
            badgeLabel: services.badgeLabelOf(rental),
            badgeType: services.badgeTypeOf(rental),
            onTap: () => onOpen(rental),
          ),
      ],
    );
  }
}
