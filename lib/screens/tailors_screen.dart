import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/tailor_model.dart';
import '../services/admin_service.dart';
import '../widgets/app_network_image.dart';

class TailorsScreen extends StatefulWidget {
  const TailorsScreen({super.key});

  @override
  State<TailorsScreen> createState() => _TailorsScreenState();
}

class _TailorsScreenState extends State<TailorsScreen> {
  List<Tailor> _tailors = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTailors();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTailors() async {
    setState(() => _isLoading = true);
    try {
      final data = await AdminService().getTailors();
      setState(() {
        _tailors = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load tailors: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _toggleAvailability(Tailor tailor, bool value) async {
    try {
      await AdminService().updateTailor(
        tailorId: tailor.id,
        firstName: tailor.firstName,
        lastName: tailor.lastName,
        experienceYears: tailor.experienceYears,
        specialization: tailor.specialization,
        address: tailor.address,
        city: tailor.city,
        state: tailor.state,
        pincode: tailor.pincode,
        visitCharge: double.tryParse(tailor.visitCharge) ?? 0.0,
        stitchingCommissionPercent: double.tryParse(tailor.stitchingCommissionPercent) ?? 1.0,
        isAvailable: value,
        isActive: tailor.isActive,
      );
      _loadTailors();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update availability: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTailors = _tailors.where((tailor) {
      final fullName = tailor.fullName.toLowerCase();
      final code = tailor.tailorCode.toLowerCase();
      final email = tailor.email.toLowerCase();
      final spec = tailor.specialization.toLowerCase();
      final city = tailor.city.toLowerCase();

      return _searchQuery.isEmpty ||
          fullName.contains(_searchQuery) ||
          code.contains(_searchQuery) ||
          email.contains(_searchQuery) ||
          spec.contains(_searchQuery) ||
          city.contains(_searchQuery);
    }).toList();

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
                  'Tailor Directory',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  'Manage workshop team, capacities, stitching commissions, and service assignments',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width < 600
                      ? double.infinity
                      : 320,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search by Name, Code, Spec, City...',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Colors.grey,
                        size: 18,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width < 600
                      ? double.infinity
                      : null,
                  child: ElevatedButton.icon(
                    onPressed: () => _showTailorDialog(),
                    icon: const Icon(Icons.person_add_rounded, size: 20),
                    label: const Text('Add Tailor'),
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
          ],
        ),
        const SizedBox(height: 30),

        // Tailor Directory Table
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: Colors.grey[100]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(50.0),
                        child: CircularProgressIndicator(
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    )
                  : filteredTailors.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(50.0),
                            child: Text('No tailors found.'),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: constraints.maxWidth,
                                ),
                                child: DataTable(
                                  headingRowHeight: 56,
                                  dataRowMinHeight: 76,
                                  dataRowMaxHeight: 76,
                                  horizontalMargin: 24,
                                  columnSpacing: 24,
                                  headingRowColor: WidgetStateProperty.all(
                                    Colors.grey[50],
                                  ),
                                  columns: const [
                                    DataColumn(
                                      label: Text(
                                        'TAILOR',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'CONTACT INFO',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'RATING & EXP',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'ORDERS & EARNINGS',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'AVAILABILITY',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'ACTIONS',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                  rows: filteredTailors
                                      .map((tailor) => _buildTailorRow(tailor))
                                      .toList(),
                                ),
                              ),
                            );
                          },
                        ),
            ],
          ),
        ),
      ],
    );
  }

  DataRow _buildTailorRow(Tailor tailor) {
    final name = tailor.fullName;
    final email = tailor.email.isNotEmpty ? tailor.email : 'N/A';
    final phone = tailor.mobile.isNotEmpty
        ? '+${tailor.countryCode} ${tailor.mobile}'
        : 'N/A';
    final code = tailor.tailorCode;
    final exp = '${tailor.experienceYears} Yrs';
    final rating = tailor.rating;

    final isAvailable = tailor.isAvailable;

    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFF3E5F5),
                backgroundImage: tailor.profileImage.isNotEmpty
                    ? appNetworkImageProvider(tailor.profileImage)
                    : null,
                child: tailor.profileImage.isEmpty
                    ? Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'T',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6A1B9A),
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    code,
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(email, style: const TextStyle(fontSize: 13)),
              Text(
                phone,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
        DataCell(
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
              Text(
                rating,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                ' ($exp)',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '₹${tailor.totalEarnings}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                '${tailor.completedOrders} Completed',
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
            ],
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isAvailable ? Colors.green[50] : Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isAvailable ? 'AVAILABLE' : 'ON LEAVE',
              style: TextStyle(
                color: isAvailable ? Colors.green[700] : Colors.orange[700],
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => _showTailorDetailsDialog(tailor),
                tooltip: 'View Profile',
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Color(0xFF6A1B9A),
                ),
                onPressed: () => _showTailorDialog(tailor: tailor),
                tooltip: 'Edit Profile',
              ),
              Transform.scale(
                scale: 0.7,
                child: Switch(
                  value: isAvailable,
                  onChanged: (val) => _toggleAvailability(tailor, val),
                  activeColor: const Color(0xFF6A1B9A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showTailorDetailsDialog(Tailor tailor) {
    final name = tailor.fullName;
    final email = tailor.email.isNotEmpty ? tailor.email : 'N/A';
    final phone = tailor.mobile.isNotEmpty
        ? '+${tailor.countryCode} ${tailor.mobile}'
        : 'N/A';
    final fullAddress = '${tailor.address}, ${tailor.city}, ${tailor.state} - ${tailor.pincode}';

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.zero,
            content: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: const BoxConstraints(maxWidth: 550, maxHeight: 750),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 120,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3E5F5),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 20,
                        right: 20,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF6A1B9A)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 60),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: const Color(0xFFF3E5F5),
                            backgroundImage: tailor.profileImage.isNotEmpty
                                ? appNetworkImageProvider(tailor.profileImage)
                                : null,
                            child: tailor.profileImage.isEmpty
                                ? Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'T',
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF6A1B9A),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Tailor Code: ${tailor.tailorCode}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailItem(
                            Icons.alternate_email_rounded,
                            'Email Address',
                            email,
                          ),
                          _detailItem(
                            Icons.phone_android_rounded,
                            'Phone Number',
                            phone,
                          ),
                          _detailItem(
                            Icons.timeline_outlined,
                            'Experience Years',
                            '${tailor.experienceYears} Years',
                          ),
                          _detailItem(
                            Icons.star_outline_rounded,
                            'Specialization',
                            tailor.specialization.isNotEmpty ? tailor.specialization : 'N/A',
                          ),
                          _detailItem(
                            Icons.monetization_on_outlined,
                            'Visit Charge & Stitching Comm.',
                            'Visit Charge: ₹${tailor.visitCharge} | Comm: ${tailor.stitchingCommissionPercent}%',
                          ),
                          _detailItem(
                            Icons.home_outlined,
                            'Workshop Address',
                            fullAddress,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showTailorDialog({Tailor? tailor}) {
    final isEditing = tailor != null;
    final firstNameController = TextEditingController(text: isEditing ? tailor.firstName : '');
    final lastNameController = TextEditingController(text: isEditing ? tailor.lastName : '');
    final emailController = TextEditingController(text: isEditing ? tailor.email : '');
    final passwordController = TextEditingController();
    final mobileController = TextEditingController(text: isEditing ? tailor.mobile : '');
    final countryCodeController = TextEditingController(text: isEditing ? tailor.countryCode : '91');
    final expController = TextEditingController(text: isEditing ? tailor.experienceYears.toString() : '1');
    final specController = TextEditingController(text: isEditing ? tailor.specialization : '');
    final addressController = TextEditingController(text: isEditing ? tailor.address : '');
    final cityController = TextEditingController(text: isEditing ? tailor.city : '');
    final stateController = TextEditingController(text: isEditing ? tailor.state : '');
    final pincodeController = TextEditingController(text: isEditing ? tailor.pincode : '');
    final visitChargeController = TextEditingController(text: isEditing ? tailor.visitCharge : '0');
    final commissionController = TextEditingController(text: isEditing ? tailor.stitchingCommissionPercent : '1');

    Uint8List? mainImageBytes;
    String? mainImageFileName;
    final ImagePicker picker = ImagePicker();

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
                    constraints: const BoxConstraints(maxWidth: 700, maxHeight: 800),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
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
                                Icons.person_add_alt_1_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(width: 16),
                              Text(
                                isEditing ? 'Update Tailor Profile' : 'Register New Tailor',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.person_outline,
                                        'First Name',
                                        'e.g. Sunil',
                                        firstNameController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.person_outline,
                                        'Last Name',
                                        'e.g. Verma',
                                        lastNameController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (!isEditing) ...[
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildDialogField(
                                          Icons.email_outlined,
                                          'Email Address',
                                          'sunil.verma@rusticfit.com',
                                          emailController,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _buildDialogField(
                                          Icons.lock_outline,
                                          'Password',
                                          '••••••••',
                                          passwordController,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: _buildDialogField(
                                          Icons.public_outlined,
                                          'Code',
                                          '91',
                                          countryCodeController,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        flex: 5,
                                        child: _buildDialogField(
                                          Icons.phone_android_outlined,
                                          'Mobile Number',
                                          '9876543210',
                                          mobileController,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.timeline_outlined,
                                        'Experience Years',
                                        '1',
                                        expController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.percent_outlined,
                                        'Stitching Commission (%)',
                                        '1.00',
                                        commissionController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.monetization_on_outlined,
                                        'Visit Charge',
                                        '0.00',
                                        visitChargeController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _buildDialogField(
                                  Icons.star_outline_rounded,
                                  'Specialization',
                                  'e.g. Suit Stitching, Custom Shirt fit',
                                  specController,
                                ),
                                const SizedBox(height: 16),
                                _buildDialogField(
                                  Icons.home_outlined,
                                  'Workshop Address Line',
                                  'e.g. House No. 1',
                                  addressController,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.location_city_outlined,
                                        'City',
                                        'e.g. Faridabad',
                                        cityController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.map_outlined,
                                        'State',
                                        'e.g. Haryana',
                                        stateController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.pin_drop_outlined,
                                        'Pincode',
                                        '1600068',
                                        pincodeController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    if (mainImageBytes != null)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.memory(
                                          mainImageBytes!,
                                          height: 80,
                                          width: 80,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    else if (isEditing && tailor.profileImage.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: AppNetworkImage(
                                          imageUrl: tailor.profileImage,
                                          height: 80,
                                          width: 80,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    else
                                      Container(
                                        height: 80,
                                        width: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Icon(Icons.person, size: 30, color: Colors.grey),
                                      ),
                                    const SizedBox(width: 16),
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        final XFile? file = await picker.pickImage(source: ImageSource.gallery);
                                        if (file != null) {
                                          final bytes = await file.readAsBytes();
                                          setDialogState(() {
                                            mainImageBytes = bytes;
                                            mainImageFileName = file.name;
                                          });
                                        }
                                      },
                                      icon: const Icon(Icons.photo_library_outlined, size: 16),
                                      label: const Text('Pick Profile Photo'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF6A1B9A),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () async {
                                  if (firstNameController.text.isEmpty ||
                                      lastNameController.text.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Please fill all required profile fields')),
                                    );
                                    return;
                                  }

                                  if (!isEditing) {
                                    if (emailController.text.isEmpty ||
                                        passwordController.text.isEmpty ||
                                        mobileController.text.isEmpty) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Please fill email, password, and mobile')),
                                      );
                                      return;
                                    }
                                  }

                                  try {
                                    if (isEditing) {
                                      await AdminService().updateTailor(
                                        tailorId: tailor.id,
                                        firstName: firstNameController.text.trim(),
                                        lastName: lastNameController.text.trim(),
                                        experienceYears: int.tryParse(expController.text) ?? 1,
                                        specialization: specController.text.trim(),
                                        address: addressController.text.trim(),
                                        city: cityController.text.trim(),
                                        state: stateController.text.trim(),
                                        pincode: pincodeController.text.trim(),
                                        visitCharge: double.tryParse(visitChargeController.text) ?? 0.0,
                                        stitchingCommissionPercent: double.tryParse(commissionController.text) ?? 1.0,
                                        profileImageBytes: mainImageBytes,
                                        profileImageFileName: mainImageFileName,
                                      );
                                    } else {
                                      await AdminService().createTailor(
                                        firstName: firstNameController.text.trim(),
                                        lastName: lastNameController.text.trim(),
                                        email: emailController.text.trim(),
                                        password: passwordController.text.trim(),
                                        mobile: mobileController.text.trim(),
                                        countryCode: countryCodeController.text.trim(),
                                        experienceYears: int.tryParse(expController.text) ?? 1,
                                        specialization: specController.text.trim(),
                                        address: addressController.text.trim(),
                                        city: cityController.text.trim(),
                                        state: stateController.text.trim(),
                                        pincode: pincodeController.text.trim(),
                                        visitCharge: double.tryParse(visitChargeController.text) ?? 0.0,
                                        stitchingCommissionPercent: double.tryParse(commissionController.text) ?? 1.0,
                                        profileImageBytes: mainImageBytes,
                                        profileImageFileName: mainImageFileName,
                                      );
                                    }
                                    _loadTailors();
                                    if (mounted) Navigator.pop(context);
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Failed to save tailor: $e'),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6A1B9A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text(isEditing ? 'Save Changes' : 'Add Tailor', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ],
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

  Widget _detailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF6A1B9A)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
