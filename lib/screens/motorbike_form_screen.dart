import 'package:flutter/material.dart';
import 'package:moto_rent/moto_rent.dart';
import '../app_services.dart';
import 'common.dart';

/// Add a motorbike, or edit one when [motorbike] is given (tap a bike in the list).
class MotorbikeFormScreen extends StatefulWidget {
  const MotorbikeFormScreen({super.key, this.motorbike});

  final Motorbike? motorbike;

  @override
  State<MotorbikeFormScreen> createState() => _MotorbikeFormScreenState();
}

class _MotorbikeFormScreenState extends State<MotorbikeFormScreen> {
  final AppServices services = AppServices.instance;
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  MotorbikeType _type = MotorbikeType.scooter;
  String? _error;

  @override
  void initState() {
    super.initState();
    final bike = widget.motorbike;
    if (bike != null) {
      _plateController.text = bike.plateNumber;
      _priceController.text = (bike.dailyPriceCents / 100).toStringAsFixed(2);
      _type = bike.type;
    }
  }

  @override
  void dispose() {
    _plateController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    final bike = widget.motorbike;
    try {
      final price = parseMoney(_priceController.text);
      String message;
      if (bike == null) {
        final created = services.motorbikes.add(
          plateNumber: _plateController.text,
          type: _type,
          dailyPriceCents: price,
        );
        message = 'Motorbike ${created.plateNumber} added';
      } else {
        services.motorbikes.update(
          bike,
          plateNumber: _plateController.text,
          type: _type,
          dailyPriceCents: price,
        );
        message = 'Motorbike ${bike.plateNumber} updated';
      }
      services.save();
      Navigator.of(context).pop(message);
    } catch (error) {
      setState(() => _error = errorMessage(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.motorbike != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Motorbike' : 'Add Motorbike')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MotorbikeForm(
            plateController: _plateController,
            priceController: _priceController,
            type: _type,
            onTypeChanged: (type) {
              if (type != null) setState(() => _type = type);
            },
          ),
          ErrorMessage(message: _error),
          const SizedBox(height: 8),
          AppButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }
}

/// The three inputs of the form: plate, type, daily price.
class MotorbikeForm extends StatelessWidget {
  const MotorbikeForm({
    super.key,
    required this.plateController,
    required this.priceController,
    required this.type,
    required this.onTypeChanged,
  });

  final TextEditingController plateController;
  final TextEditingController priceController;
  final MotorbikeType type;
  final ValueChanged<MotorbikeType?> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Plate number',
          hintText: 'e.g. 1A-1234',
          controller: plateController,
        ),
        const SizedBox(height: 16),
        AppDropdown<MotorbikeType>(
          label: 'Type',
          value: type,
          items: MotorbikeType.values,
          itemLabel: (item) => item.label,
          onChanged: onTypeChanged,
        ),
        const SizedBox(height: 4),
        Text(
          'Minimum ${type.minimumDays} day(s). Late fee: '
          '${type.lateFeePercent}% of the daily price per late day.',
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Daily price (\$)',
          hintText: '0.00',
          controller: priceController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
  }
}
