import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../main.dart';

// ---------- from widgets/add_fab.dart ----------
/// Round "+" button. Used in: Motorbike List, Customer List, Rental List.
class AddFab extends StatelessWidget {
  const AddFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.text,
      shape: const CircleBorder(),
      child: const Icon(Icons.add),
    );
  }
}

// ---------- from widgets/app_bottom_navigation.dart ----------
/// Bottom bar: 0 Home, 1 Bikes, 2 Customers, 3 Rentals.
/// Used in: Home, Motorbike List, Customer List, Rental List.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.primary,
      currentIndex: currentIndex,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.surface,
      showUnselectedLabels: true,
      onTap: onTabSelected,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.two_wheeler),
          label: 'Bikes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people_outline),
          activeIcon: Icon(Icons.people),
          label: 'Customers',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          activeIcon: Icon(Icons.receipt_long),
          label: 'Rentals',
        ),
      ],
    );
  }
}

// ---------- from widgets/app_button.dart ----------
/// Full-width button. [onPressed] null = disabled (grey).
/// Used in: Home, Motorbike Form, Customer Form, Rental Form, Rental Detail.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isOutlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isOutlined;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final text = Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15));

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: isOutlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                disabledForegroundColor: AppColors.text,
                backgroundColor: AppColors.surface,
                shape: shape,
                side: BorderSide(
                  color: onPressed == null ? AppColors.background : AppColors.primary,
                  width: 1.5,
                ),
              ),
              child: text,
            )
          : ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.background,
                disabledForegroundColor: AppColors.text,
                elevation: 0,
                shape: shape,
              ),
              child: text,
            ),
    );
  }
}

// ---------- from widgets/app_dropdown.dart ----------
/// Dropdown list. [itemLabel] gives the text shown for each item.
/// Used in: Motorbike Form (type), Rental Form (customer, motorbike),
/// Rental Detail (payment method).
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.value,
    this.hintText = 'Select',
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: appInputDecoration(
        label: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          hint: Text(hintText),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(value: item, child: Text(itemLabel(item))),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ---------- from widgets/app_snack_bar.dart ----------
/// Short message at the bottom ("Payment saved", "Motorbike 5E-7890 added").
void showAppSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
    ),
  );
}

// ---------- from widgets/app_text_field.dart ----------
/// Text input. Used in: Motorbike Form, Customer Form, Customer List (search).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.keyboardType,
    this.onChanged,
    this.prefixIcon,
  });

  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    final icon = prefixIcon;
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: appInputDecoration(
        label: label,
        hint: hintText,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
    );
  }
}

// ---------- from widgets/app_tile.dart ----------
/// One card of a list: round icon, title, small text, and something on the right.
/// MotorbikeTile, CustomerTile and RentalTile are built with it.
class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final right = trailing;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.text)),
                  ],
                ),
              ),
              if (right != null) right,
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- from widgets/confirm_dialog.dart ----------
/// Asks "are you sure?" before an action that cannot be undone
/// (save a payment, return a motorbike). Returns true only if the owner confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

// ---------- from widgets/date_field.dart ----------
/// Tap to pick a date. Used twice in Rental Form (start date, end date).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final current = value;
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: current ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: appInputDecoration(
          label: label,
          suffixIcon: const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
        ),
        child: Text(
          current == null ? 'Select date' : formatDate(current),
          style: TextStyle(color: AppColors.text),
        ),
      ),
    );
  }
}

// ---------- from widgets/empty_state.dart ----------
/// Big icon and a message when a list is empty.
/// Used in: Home (no active rentals), Motorbike List, Customer List, Rental List.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(message, style: const TextStyle(color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}

// ---------- from widgets/error_message.dart ----------
/// Red error box with an icon. Shows nothing when [message] is null.
/// Used in: all four form screens and Rental Detail.
class ErrorMessage extends StatelessWidget {
  const ErrorMessage({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.text),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- from widgets/rental_tile.dart ----------
/// One rental in a list: customer, bike plate, period, and a colored badge
/// ("Due $24.00", "Paid", "Returned"). Used in: Home, Rental List.
class RentalTile extends StatelessWidget {
  const RentalTile({
    super.key,
    required this.customerName,
    required this.bikePlate,
    required this.period,
    required this.badgeLabel,
    required this.badgeType,
    required this.onTap,
  });

  final String customerName;
  final String bikePlate;
  final String period;
  final String badgeLabel;
  final BadgeType badgeType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      title: customerName,
      subtitle: '$bikePlate | $period',
      icon: Icons.receipt_long,
      trailing: StatusBadge(label: badgeLabel, type: badgeType),
      onTap: onTap,
    );
  }
}

// ---------- from widgets/status_badge.dart ----------
/// success = dark blue (Available, Paid), warning and danger = yellow (Rented, Due),
/// info and neutral = light blue (Active, Returned).
enum BadgeType { success, warning, danger, info, neutral }

/// Small colored pill with a text: "Available", "Rented", "Due $24.00", "Returned" ...
/// Used in: Motorbike List, Home, Rental List, Rental Detail.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.type = BadgeType.neutral});

  final String label;
  final BadgeType type;

  Color get _background => switch (type) {
        BadgeType.success => AppColors.primary,
        BadgeType.warning => AppColors.accent,
        BadgeType.danger => AppColors.accent,
        BadgeType.info => AppColors.background,
        BadgeType.neutral => AppColors.background,
      };

  Color get _foreground => type == BadgeType.success ? AppColors.surface : AppColors.text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: _foreground,
        ),
      ),
    );
  }
}

// ---------- from widgets/warning_section.dart ----------
/// Amber box with the warnings for the owner (late return, late payment, due soon).
/// Shows nothing when the list is empty. Used in: Home, Rental Detail.
class WarningSection extends StatelessWidget {
  const WarningSection({super.key, required this.warnings});

  final List<RentalWarning> warnings;

  @override
  Widget build(BuildContext context) {
    if (warnings.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.text),
              SizedBox(width: 8),
              Text(
                'Warnings',
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                warning.message,
                style: const TextStyle(fontSize: 13, color: AppColors.text),
              ),
            ),
        ],
      ),
    );
  }
}
