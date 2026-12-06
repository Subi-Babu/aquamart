import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';
import 'osm_address_picker.dart';

class ServiceBookingScreen extends StatefulWidget {
  const ServiceBookingScreen({super.key});

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final _modelCtrl = TextEditingController(
    text: 'AquaMart PureFlow Pro 12L RO+UV',
  );
  final _addressCtrl = TextEditingController(
    text: 'Indiranagar 100ft Rd, Bengaluru',
  );
  final _notesCtrl = TextEditingController();

  String _serviceType = 'Installation';
  String _slot = '10:00 AM - 1:00 PM';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _modelCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final serviceProv = context.read<ServiceProvider>();

    final booking = await serviceProv.bookService(
      user: user,
      serviceType: _serviceType,
      purifierModel: _modelCtrl.text.trim(),
      preferredDate: DateFormat('dd MMM yyyy').format(_selectedDate),
      preferredSlot: _slot,
      address: _addressCtrl.text.trim(),
      issueNotes: _notesCtrl.text.trim(),
    );

    if (!mounted) return;
    _notesCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Service Ticket ${booking.id} synced to Admin Service Desk!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final serviceProv = context.watch<ServiceProvider>();
    final bookings = serviceProv.bookings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Book Technician Service',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'RO installation, filter replacement, annual AMC, or TDS calibration.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in const [
                      'Installation',
                      'Filter Change',
                      'AMC Plan',
                      'Repair',
                    ])
                      ChoiceChip(
                        label: Text(type),
                        selected: _serviceType == type,
                        onSelected: (_) => setState(() => _serviceType = type),
                        selectedColor: AppColors.deepOcean,
                        labelStyle: TextStyle(
                          color: _serviceType == type ? Colors.white : null,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _modelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Purifier / Dispenser Model',
                    prefixIcon: Icon(Icons.water_drop_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 60)),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 17),
                        label: Text(DateFormat('dd MMM yyyy').format(_selectedDate)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _slot,
                        decoration: const InputDecoration(labelText: 'Time Slot'),
                        items: const [
                          DropdownMenuItem(
                            value: '10:00 AM - 1:00 PM',
                            child: Text('10 AM - 1 PM'),
                          ),
                          DropdownMenuItem(
                            value: '2:00 PM - 5:00 PM',
                            child: Text('2 PM - 5 PM'),
                          ),
                          DropdownMenuItem(
                            value: '5:00 PM - 8:00 PM',
                            child: Text('5 PM - 8 PM'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _slot = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _addressCtrl,
                  decoration: InputDecoration(
                    labelText: 'Service Address',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    suffixIcon: IconButton(
                      tooltip: 'Pick on OSM Map',
                      onPressed: () async {
                        final picked =
                            await Navigator.of(context).push<PickedAddress>(
                          MaterialPageRoute(
                            builder: (_) => const OsmAddressPickerScreen(),
                          ),
                        );
                        if (picked != null) {
                          _addressCtrl.text = picked.address;
                        }
                      },
                      icon: const Icon(Icons.map_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Issue / TDS Notes (Optional)',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: serviceProv.isSubmitting ? null : _submit,
                    icon: const Icon(Icons.handyman_outlined),
                    label: Text(
                      serviceProv.isSubmitting
                          ? 'Submitting Ticket...'
                          : 'Schedule Technician Visit',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'My Service Tickets',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (bookings.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No service visits booked yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          for (final b in bookings)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.vibrantCyan.withValues(alpha: 0.14),
                    child: const Icon(
                      Icons.build_outlined,
                      color: AppColors.deepOcean,
                    ),
                  ),
                  title: Text(
                    '${b.serviceType} · ${b.id}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${b.purifierModel}\n${b.preferredDate} (${b.preferredSlot})',
                  ),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(
                      b.status,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
