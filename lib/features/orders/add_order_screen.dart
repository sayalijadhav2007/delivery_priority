import 'package:dual_role_delivery_app/application/controllers/order_controller.dart';
import 'package:dual_role_delivery_app/core/utils/mumbai_areas.dart';
import 'package:dual_role_delivery_app/core/widgets/gradient_button.dart';
import 'package:dual_role_delivery_app/domain/models/customer_review.dart';
import 'package:dual_role_delivery_app/domain/models/food_urgency.dart';
import 'package:dual_role_delivery_app/domain/models/location.dart';
import 'package:dual_role_delivery_app/domain/models/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geocoding/geocoding.dart' as geo;

class AddOrderScreen extends ConsumerStatefulWidget {
  const AddOrderScreen({super.key});

  @override
  ConsumerState<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends ConsumerState<AddOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerName = TextEditingController();
  final _contact = TextEditingController();
  final _address = TextEditingController();
  final _items = TextEditingController();
  final _totalAmount = TextEditingController();
  bool _saving = false;
  late MumbaiArea _pickupArea;
  late MumbaiArea _deliveryArea;
  late Location _deliveryLocation;
  bool _geoLoading = false;
  String? _geoStatus;

  @override
  void initState() {
    super.initState();
    _pickupArea = mumbaiAreas.first;
    _deliveryArea = mumbaiAreas.last;
    _deliveryLocation = _deliveryArea.location;
    _address.text = _deliveryArea.label;
  }

  @override
  void dispose() {
    _customerName.dispose();
    _contact.dispose();
    _address.dispose();
    _items.dispose();
    _totalAmount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    final total = double.tryParse(_totalAmount.text.trim()) ?? 0;
    final order = Order(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      customerName: _customerName.text.trim(),
      foodName: _items.text.trim(),
      pickup: _pickupArea.location,
      destination: _deliveryLocation,
      urgency: FoodUrgency.medium,
      customerReview: const CustomerReview(rating: 4.0),
      orderTime: DateTime.now(),
      customerContact: _contact.text.trim(),
      deliveryAddress: _address.text.trim(),
      orderItems: _items.text.trim(),
      totalAmount: total,
    );

    await ref.read(orderControllerProvider.notifier).addOrder(order);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order added successfully')),
    );
    context.go('/orders');
  }

  Future<void> _geocodeAddress() async {
    final query = _address.text.trim();
    if (query.isEmpty) {
      setState(() => _geoStatus = 'Enter a delivery address first.');
      return;
    }
    setState(() {
      _geoLoading = true;
      _geoStatus = null;
    });
    try {
      final results = await geo.locationFromAddress(query);
      if (results.isEmpty) {
        setState(() => _geoStatus = 'No location found for this address.');
      } else {
        final loc = results.first;
        setState(() {
          _deliveryLocation = Location(loc.latitude, loc.longitude);
          _geoStatus =
              'Found location: ${loc.latitude.toStringAsFixed(4)}, ${loc.longitude.toStringAsFixed(4)}';
        });
      }
    } catch (_) {
      setState(() => _geoStatus = 'Unable to fetch coordinates right now.');
    } finally {
      setState(() => _geoLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Order'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Details',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _customerName,
                            decoration: const InputDecoration(
                              labelText: 'Customer Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Customer name is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _contact,
                            decoration: const InputDecoration(
                              labelText: 'Contact Number',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Contact number is required';
                              }
                              if (value.trim().length < 7) {
                                return 'Enter a valid contact number';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _address,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Address',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Delivery address is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _geoLoading ? null : _geocodeAddress,
                                  icon: const Icon(Icons.place_outlined),
                                  label: Text(
                                    _geoLoading
                                        ? 'Locating...'
                                        : 'Locate Address',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_geoStatus != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _geoStatus!,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                          const SizedBox(height: 16),
                          DropdownButtonFormField<MumbaiArea>(
                            key: ValueKey(_pickupArea),
                            initialValue: _pickupArea,
                            decoration: const InputDecoration(
                              labelText: 'Pickup Area',
                              prefixIcon: Icon(Icons.store_outlined),
                            ),
                            items: mumbaiAreas
                                .map(
                                  (area) => DropdownMenuItem(
                                    value: area,
                                    child: Text(area.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _pickupArea = value);
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<MumbaiArea>(
                            key: ValueKey(_deliveryArea),
                            initialValue: _deliveryArea,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Area',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            items: mumbaiAreas
                                .map(
                                  (area) => DropdownMenuItem(
                                    value: area,
                                    child: Text(area.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() {
                                _deliveryArea = value;
                                _deliveryLocation = value.location;
                                _address.text = value.label;
                                _geoStatus = null;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _items,
                            decoration: const InputDecoration(
                              labelText: 'Order Items',
                              prefixIcon: Icon(Icons.fastfood_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Order items are required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _totalAmount,
                            decoration: const InputDecoration(
                              labelText: 'Total Amount',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Total amount is required';
                              }
                              final parsed = double.tryParse(value.trim());
                              if (parsed == null || parsed <= 0) {
                                return 'Enter a valid amount';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _saving
                ? const Center(child: CircularProgressIndicator())
                : GradientButton(
                    onPressed: _submit,
                    label: 'Add Order',
                    icon: Icons.add_circle_outline,
                    colors: const [Color(0xFF7B5CFF), Color(0xFF2D9CFF)],
                  ),
          ],
        ),
      ),
    );
  }
}
