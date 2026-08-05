import 'package:flutter/material.dart';

import '../models/service_location_model.dart';
import '../services/admin_service.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  List<ServiceLocation> _locations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  Future<void> _loadLocations() async {
    setState(() => _isLoading = true);
    try {
      final data = await AdminService().getServiceLocations();
      setState(() {
        _locations = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load locations: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _toggleEnabled(ServiceLocation location, bool val) async {
    try {
      await AdminService().updateServiceLocation(
        serviceLocationId: location.id,
        stateName: location.stateName,
        cityName: location.cityName,
        pincode: location.pincode,
        deliveryCharge: double.tryParse(location.deliveryCharge) ?? 0.0,
        minimumOrderAmount: double.tryParse(location.minimumOrderAmount) ?? 0.0,
        pickupAvailable: location.pickupAvailable,
        homeVisitAvailable: location.homeVisitAvailable,
        deliveryAvailable: location.deliveryAvailable,
        estimatedDeliveryDays: location.estimatedDeliveryDays,
        isActive: val,
      );
      _loadLocations();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update location status: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 20,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Service Locations',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  'Manage city-wise operations and service availability',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : null,
              child: ElevatedButton.icon(
                onPressed: () => _showLocationDialog(),
                icon: const Icon(Icons.add_location_alt_rounded, size: 20),
                label: const Text('Enable New City'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A1B9A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        _isLoading
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(50.0),
                  child: CircularProgressIndicator(color: Color(0xFF6A1B9A)),
                ),
              )
            : _locations.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(50.0),
                      child: Text('No service locations registered.'),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisExtent: isMobile ? 320 : 360,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        itemCount: _locations.length,
                        itemBuilder: (context, index) {
                          return _buildLocationCard(_locations[index]);
                        },
                      );
                    },
                  ),
      ],
    );
  }

  Widget _buildLocationCard(ServiceLocation location) {
    bool isEnabled = location.isActive;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: isEnabled ? Colors.white : Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.cityName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    location.stateName,
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                ],
              ),
              PopupMenuButton<String>(
                onSelected: (val) {
                  if (val == 'edit') {
                    _showLocationDialog(location: location);
                  } else if (val == 'delete') {
                    _confirmDelete(location);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16),
                        SizedBox(width: 8),
                        Text('Edit Details', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 16, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete Location', style: TextStyle(fontSize: 13, color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                icon: const Icon(Icons.more_vert, color: Colors.grey),
              ),
            ],
          ),
          const Divider(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatsItem(location.pincode, 'Pincode'),
              _buildStatsItem('${location.estimatedDeliveryDays} days', 'Delivery Time'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatsItem('₹${location.deliveryCharge}', 'Charge'),
              _buildStatsItem('₹${location.minimumOrderAmount}', 'Min Order'),
            ],
          ),
          const Divider(height: 15),
          // Available Services Badges
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              if (location.deliveryAvailable)
                _buildServiceBadge('Delivery', Colors.blue),
              if (location.pickupAvailable)
                _buildServiceBadge('Pickup', Colors.teal),
              if (location.homeVisitAvailable)
                _buildServiceBadge('Home Visit', Colors.indigo),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEnabled ? 'ACTIVE' : 'DISABLED',
                style: TextStyle(
                  color: isEnabled ? Colors.green : Colors.red,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Transform.scale(
                scale: 0.7,
                child: Switch(
                  value: isEnabled,
                  onChanged: (val) => _toggleEnabled(location, val),
                  activeColor: const Color(0xFF6A1B9A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatsItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF6A1B9A),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showLocationDialog({ServiceLocation? location}) {
    final isEditing = location != null;
    final cityController = TextEditingController(
      text: isEditing ? location.cityName : '',
    );
    final stateController = TextEditingController(
      text: isEditing ? location.stateName : '',
    );
    final pincodeController = TextEditingController(
      text: isEditing ? location.pincode : '',
    );
    final deliveryChargeController = TextEditingController(
      text: isEditing ? location.deliveryCharge : '0.00',
    );
    final minOrderController = TextEditingController(
      text: isEditing ? location.minimumOrderAmount : '0.00',
    );
    final estDeliveryDaysController = TextEditingController(
      text: isEditing ? location.estimatedDeliveryDays.toString() : '2',
    );
    final displayOrderController = TextEditingController(
      text: isEditing ? location.displayOrder.toString() : '1',
    );

    bool pickupAvailable = isEditing ? location.pickupAvailable : true;
    bool homeVisitAvailable = isEditing ? location.homeVisitAvailable : true;
    bool deliveryAvailable = isEditing ? location.deliveryAvailable : true;
    bool isActive = isEditing ? location.isActive : true;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(
            parent: anim1,
            curve: Curves.easeOutBack,
          ).value.clamp(0.8, 1.0),
          child: FadeTransition(
            opacity: anim1,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: EdgeInsets.zero,
              content: StatefulBuilder(
                builder: (context, setDialogState) {
                  return Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    constraints: const BoxConstraints(maxWidth: 550),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: const BoxDecoration(
                              color: Color(0xFF6A1B9A),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.add_location_alt_rounded,
                                  color: Colors.white,
                                  size: 28,
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  isEditing
                                      ? 'Edit Service Location'
                                      : 'Enable Service Location',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.location_city,
                                        'City Name',
                                        'Faridabad',
                                        cityController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.map_outlined,
                                        'State Name',
                                        'Haryana',
                                        stateController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.pin_drop_rounded,
                                        'Pincode',
                                        '121001',
                                        pincodeController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.local_shipping,
                                        'Est. Days',
                                        '2',
                                        estDeliveryDaysController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.currency_rupee,
                                        'Delivery Charge',
                                        '0.00',
                                        deliveryChargeController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.shopping_bag_outlined,
                                        'Min. Order',
                                        '0.00',
                                        minOrderController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _buildDialogField(
                                  Icons.sort,
                                  'Display Order',
                                  '1',
                                  displayOrderController,
                                ),
                                const SizedBox(height: 16),
                                const Divider(),
                                const SizedBox(height: 8),
                                const Text(
                                  'Available Services',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SwitchListTile(
                                  title: const Text('Home Delivery Available'),
                                  value: deliveryAvailable,
                                  onChanged: (val) {
                                    setDialogState(() {
                                      deliveryAvailable = val;
                                    });
                                  },
                                  activeColor: const Color(0xFF6A1B9A),
                                ),
                                SwitchListTile(
                                  title: const Text('Pickup Available'),
                                  value: pickupAvailable,
                                  onChanged: (val) {
                                    setDialogState(() {
                                      pickupAvailable = val;
                                    });
                                  },
                                  activeColor: const Color(0xFF6A1B9A),
                                ),
                                SwitchListTile(
                                  title: const Text('Home Visit Available'),
                                  value: homeVisitAvailable,
                                  onChanged: (val) {
                                    setDialogState(() {
                                      homeVisitAvailable = val;
                                    });
                                  },
                                  activeColor: const Color(0xFF6A1B9A),
                                ),
                                SwitchListTile(
                                  title: const Text('Location Active'),
                                  value: isActive,
                                  onChanged: (val) {
                                    setDialogState(() {
                                      isActive = val;
                                    });
                                  },
                                  activeColor: const Color(0xFF6A1B9A),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(
                                        'Cancel',
                                        style: TextStyle(color: Colors.grey[600]),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    ElevatedButton(
                                      onPressed: () async {
                                        if (cityController.text.isNotEmpty &&
                                            stateController.text.isNotEmpty &&
                                            pincodeController.text.isNotEmpty) {
                                          try {
                                            if (isEditing) {
                                              await AdminService().updateServiceLocation(
                                                serviceLocationId: location.id,
                                                stateName: stateController.text.trim(),
                                                cityName: cityController.text.trim(),
                                                pincode: pincodeController.text.trim(),
                                                deliveryCharge: double.tryParse(deliveryChargeController.text) ?? 0.0,
                                                minimumOrderAmount: double.tryParse(minOrderController.text) ?? 0.0,
                                                pickupAvailable: pickupAvailable,
                                                homeVisitAvailable: homeVisitAvailable,
                                                deliveryAvailable: deliveryAvailable,
                                                estimatedDeliveryDays: int.tryParse(estDeliveryDaysController.text) ?? 2,
                                                isActive: isActive,
                                              );
                                            } else {
                                              await AdminService().createServiceLocation(
                                                stateName: stateController.text.trim(),
                                                cityName: cityController.text.trim(),
                                                pincode: pincodeController.text.trim(),
                                                deliveryCharge: double.tryParse(deliveryChargeController.text) ?? 0.0,
                                                minimumOrderAmount: double.tryParse(minOrderController.text) ?? 0.0,
                                                pickupAvailable: pickupAvailable,
                                                homeVisitAvailable: homeVisitAvailable,
                                                deliveryAvailable: deliveryAvailable,
                                                estimatedDeliveryDays: int.tryParse(estDeliveryDaysController.text) ?? 2,
                                                displayOrder: int.tryParse(displayOrderController.text) ?? 1,
                                                isActive: isActive,
                                              );
                                            }
                                            _loadLocations();
                                            if (mounted) Navigator.pop(context);
                                          } catch (e) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Failed to save location: $e'),
                                                backgroundColor: Colors.redAccent,
                                                behavior: SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF6A1B9A),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 32,
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                      child: Text(
                                        isEditing ? 'Save Changes' : 'Enable Service',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogField(
    IconData icon,
    String label,
    String hint,
    TextEditingController ctrl,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: const Color(0xFF6A1B9A).withOpacity(0.5),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF6A1B9A),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(ServiceLocation location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Location?'),
        content: Text(
          'Are you sure you want to delete "${location.cityName}, ${location.stateName}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await AdminService().deleteServiceLocation(location.id);
                _loadLocations();
                if (mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete location: $e'),
                      backgroundColor: Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
