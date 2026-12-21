import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import '../main.dart';
import '../navigation.dart';
import 'common.dart';
import 'motorbike_form_screen.dart';

class MotorbikeListScreen extends StatefulWidget {
  const MotorbikeListScreen({super.key});

  @override
  State<MotorbikeListScreen> createState() => _MotorbikeListScreenState();
}

class _MotorbikeListScreenState extends State<MotorbikeListScreen> {
  final AppServices services = AppServices.instance;
  MotorbikeStatus? _filter; // null = All

  /// Add a motorbike, or edit [bike] when it is given.
  Future<void> _openForm({Motorbike? bike}) async {
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (context) => MotorbikeFormScreen(motorbike: bike)),
    );
    if (!mounted) return;
    setState(() {});
    if (message != null) showAppSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final bikes = services.motorbikes.list(status: _filter);
    return Scaffold(
      appBar: AppBar(title: const Text('Motorbikes')),
      body: Column(
        children: [
          StatusFilterSection(
            selected: _filter,
            onSelected: (status) => setState(() => _filter = status),
          ),
          Expanded(
            child: bikes.isEmpty
                ? const EmptyState(icon: Icons.two_wheeler, message: 'No motorbikes')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final bike in bikes)
                        MotorbikeTile(motorbike: bike, onTap: () => _openForm(bike: bike)),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: AddFab(onPressed: () => _openForm()),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTabSelected: (index) => goToTab(context, index),
      ),
    );
  }
}

/// The chips All / Available / Rented.
class StatusFilterSection extends StatelessWidget {
  const StatusFilterSection({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final MotorbikeStatus? selected;
  final ValueChanged<MotorbikeStatus?> onSelected;

  Widget _chip(String label, MotorbikeStatus? status) {
    final isSelected = selected == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.primary),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.text,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (value) => onSelected(status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _chip('All', null),
          _chip('Available', MotorbikeStatus.available),
          _chip('Rented', MotorbikeStatus.rented),
        ],
      ),
    );
  }
}

class MotorbikeTile extends StatelessWidget {
  const MotorbikeTile({super.key, required this.motorbike, this.onTap});

  final Motorbike motorbike;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      title: motorbike.plateNumber,
      subtitle: '${formatCents(motorbike.dailyPriceCents)} / day | ${motorbike.type.label}',
      icon: Icons.two_wheeler,
      onTap: onTap,
      trailing: StatusBadge(
        label: motorbike.isAvailable ? 'Available' : 'Rented',
        type: motorbike.isAvailable ? BadgeType.success : BadgeType.warning,
      ),
    );
  }
}
