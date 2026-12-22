import 'package:flutter/material.dart';
import '../app_services.dart';
import 'common.dart';

class MotorbikeFormScreen extends StatefulWidget {
  const MotorbikeFormScreen({super.key});

  @override
  State<MotorbikeFormScreen> createState() => _MotorbikeFormScreenState();
}

class _MotorbikeFormScreenState extends State<MotorbikeFormScreen> {
  final AppServices services = AppServices.instance;
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _plateController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    double? price = double.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) {
      setState(() {
        _error = 'Enter a valid price';
      });
      return;
    }

    try {
      services.motorbikes.add(
        plateNumber: _plateController.text,
        dailyPrice: price,
      );
      Navigator.of(context).pop();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Motorbike')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _plateController,
            decoration: const InputDecoration(
              labelText: 'Plate number (e.g. 1A-1234)',
              filled: true,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Daily price (\$)',
              filled: true,
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 20),
          AppButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }
}
