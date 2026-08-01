import 'package:flutter/material.dart';

import '../services/supabase_service.dart';

class TailorsScreen extends StatefulWidget {
  const TailorsScreen({super.key});

  @override
  State<TailorsScreen> createState() => _TailorsScreenState();
}

class _TailorsScreenState extends State<TailorsScreen> {
  List<Map<String, dynamic>> _tailors = [];
  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;
  bool _isRequestsLoading = false;
  String _activeTab = 'Active Tailors'; // 'Active Tailors', 'Pending Requests'

  @override
  void initState() {
    super.initState();
    _loadTailors();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isRequestsLoading = true);
    try {
      // final data = await SupabaseService().getTailorRequests();
      final data = <Map<String, dynamic>>[];
      setState(() {
        _requests = data.where((r) => r['status'] == 'pending').toList();
        _isRequestsLoading = false;
      });
    } catch (e) {
      setState(() => _isRequestsLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load requests: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _loadTailors() async {
    setState(() => _isLoading = true);
    try {
      // final data = await SupabaseService().getTailors();
      final data = <Map<String, dynamic>>[];
      setState(() {
        _tailors = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load tailors: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _toggleStatus(Map<String, dynamic> tailor) async {
    final currentStatus = tailor['status']?.toString() ?? 'Active';
    final newStatus = currentStatus == 'Active' ? 'On Leave' : 'Active';
    try {
      // await SupabaseService().updateTailor(tailor['id'].toString(), {
      //   'status': newStatus,
      // });
      _loadTailors();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deleteTailor(Map<String, dynamic> tailor) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Tailor?'),
        content: Text(
          'Are you sure you want to remove tailor "${tailor['name']}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // await SupabaseService().deleteTailor(tailor['id'].toString());
                _loadTailors();
                if (mounted) Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to remove tailor: $e'),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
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
                  'Tailor Management',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  'Manage your workshop team and capacity',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : null,
              child: ElevatedButton.icon(
                onPressed: () => _showTailorFormDialog(context),
                icon: const Icon(Icons.person_add_rounded, size: 20),
                label: const Text('Add New Tailor'),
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
        const SizedBox(height: 25),
        Row(
          children: [
            _buildTabChip('Active Tailors', _tailors.length),
            const SizedBox(width: 12),
            _buildTabChip('Pending Requests', _requests.length),
          ],
        ),
        const SizedBox(height: 25),
        _activeTab == 'Active Tailors'
            ? _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(50.0),
                        child: CircularProgressIndicator(
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    )
                  : _tailors.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(50.0),
                        child: Text('No tailors registered.'),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final isMobile = constraints.maxWidth < 600;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 450,
                                mainAxisExtent: isMobile ? 180 : 240,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                          itemCount: _tailors.length,
                          itemBuilder: (context, index) {
                            return _buildTailorCard(_tailors[index]);
                          },
                        );
                      },
                    )
            : _buildRequestsView(),
      ],
    );
  }

  Widget _buildTailorCard(Map<String, dynamic> tailor) {
    bool isActive = tailor['status'] == 'Active';
    final isMobile = MediaQuery.of(context).size.width < 600;
    final rating = tailor['rating']?.toString() ?? '5.0';
    final experience = tailor['experience']?.toString() ?? '0 Years';
    final imageUrl = tailor['image_url']?.toString() ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showTailorDetailsDialog(tailor),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: Colors.grey[100]!),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: isMobile ? 20 : 24,
                    backgroundColor: const Color(0xFFF3E5F5),
                    backgroundImage: imageUrl.isNotEmpty
                        ? NetworkImage(imageUrl)
                        : null,
                    child: imageUrl.isEmpty
                        ? Text(
                            tailor['name'] != null ? tailor['name'][0] : 'T',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tailor['name'] ?? '',
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tailor['specialization'] ?? 'General Tailoring',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: isMobile ? 11 : 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'delete') {
                        _deleteTailor(tailor);
                      } else if (val == 'toggle') {
                        _toggleStatus(tailor);
                      } else if (val == 'edit') {
                        _showTailorFormDialog(context, tailor: tailor);
                      } else if (val == 'password') {
                        _showChangePasswordDialog(context, tailor);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit Profile'),
                      ),
                      const PopupMenuItem(
                        value: 'password',
                        child: Text('Change Password'),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          isActive ? 'Mark as On Leave' : 'Mark as Active',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete Tailor',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.all(isMobile ? 8 : 12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Exp', experience),
                    _buildStatItem('Rating', '⭐ $rating'),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showTailorDetailsDialog(tailor),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 8 : 12,
                        ),
                        side: BorderSide(color: Colors.grey[200]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _toggleStatus(tailor),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 8 : 12,
                        ),
                        backgroundColor: const Color(
                          0xFF6A1B9A,
                        ).withOpacity(0.1),
                        foregroundColor: const Color(0xFF6A1B9A),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        isActive ? 'Leave' : 'Activate',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Color(0xFF333333),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showTailorFormDialog(
    BuildContext context, {
    Map<String, dynamic>? tailor,
  }) {
    final isEditing = tailor != null;
    final nameController = TextEditingController(
      text: isEditing ? tailor['name'] : '',
    );
    final specController = TextEditingController(
      text: isEditing ? tailor['specialization'] : '',
    );
    final expController = TextEditingController(
      text: isEditing ? tailor['experience'] : '',
    );
    final phoneController = TextEditingController(
      text: isEditing ? (tailor['phone'] ?? '') : '',
    );
    final emailController = TextEditingController(
      text: isEditing ? tailor['email'] : '',
    );
    final passwordController = TextEditingController();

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
              content: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 500),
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
                          Icon(
                            isEditing
                                ? Icons.edit_note_rounded
                                : Icons.person_add_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            isEditing
                                ? 'Edit Tailor Profile'
                                : 'Add New Tailor',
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
                          _buildDialogField(
                            Icons.person_outline_rounded,
                            'Full Name',
                            'e.g. Master Ji',
                            nameController,
                          ),
                          const SizedBox(height: 16),
                          _buildDialogField(
                            Icons.star_outline_rounded,
                            'Specialization',
                            'e.g. Suits, Lehengas',
                            specController,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDialogField(
                                  Icons.history_rounded,
                                  'Experience',
                                  'e.g. 5 Years',
                                  expController,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDialogField(
                                  Icons.phone_iphone_rounded,
                                  'Phone',
                                  '+91',
                                  phoneController,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildDialogField(
                            Icons.alternate_email_rounded,
                            'Email Address (Credentials)',
                            'tailor@ruscfit.com',
                            emailController,
                            readOnly: isEditing,
                          ),
                          if (!isEditing) ...[
                            const SizedBox(height: 16),
                            _buildDialogField(
                              Icons.lock_outline_rounded,
                              'Password (Credentials)',
                              '••••••••',
                              passwordController,
                              obscureText: true,
                            ),
                          ],
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'Discard',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () async {
                                  if (nameController.text.isNotEmpty &&
                                      emailController.text.isNotEmpty &&
                                      (isEditing ||
                                          passwordController.text.isNotEmpty)) {
                                    try {
                                      /*
                                      if (isEditing) {
                                        // Update Tailor profile
                                        final payload = {
                                          'name': nameController.text.trim(),
                                          'specialization': specController.text.trim(),
                                          'experience': expController.text.trim(),
                                          'phone': phoneController.text.trim(),
                                        };
                                        await SupabaseService().updateTailor(
                                          tailor['id'].toString(),
                                          payload,
                                        );
                                        _loadTailors();
                                        if (mounted) Navigator.pop(context);
                                      } else {
                                        // 1. Register Auth credentials
                                        final uid = await SupabaseService().registerUserCredentials(
                                          emailController.text.trim(),
                                          passwordController.text,
                                        );

                                        // 2. Create Tailor profile linked via uid
                                        final payload = {
                                          'id': uid,
                                          'name': nameController.text.trim(),
                                          'email': emailController.text.trim(),
                                          'specialization': specController.text.trim(),
                                          'experience': expController.text.trim(),
                                          'phone': phoneController.text.trim(),
                                          'status': 'Active',
                                          'rating': 5.0,
                                        };
                                        await SupabaseService().createTailor(payload);
                                        _loadTailors();
                                        if (mounted) Navigator.pop(context);
                                      }
                                      */
                                      _loadTailors();
                                      if (mounted) Navigator.pop(context);
                                    } catch (e) {
                                      String errorMessage =
                                          'Failed to save tailor details: $e';
                                      if (e.toString().contains(
                                        'over_email_send_rate_limit',
                                      )) {
                                        errorMessage =
                                            'Email rate limit reached. Please disable "Confirm Email" in your Supabase Auth providers dashboard.';
                                      } else if (e.toString().contains(
                                            '23505',
                                          ) ||
                                          e.toString().contains(
                                            'duplicate key',
                                          )) {
                                        errorMessage =
                                            'A tailor with this email is already registered.';
                                      }
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(errorMessage),
                                          backgroundColor: Colors.redAccent,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isEditing
                                              ? 'Name and Email are required.'
                                              : 'Name, Email and Password are required.',
                                        ),
                                        backgroundColor: Colors.orangeAccent,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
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
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  isEditing
                                      ? 'Update Profile'
                                      : 'Register Tailor',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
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
            ),
          ),
        );
      },
    );
  }

  void _showTailorDetailsDialog(Map<String, dynamic> tailor) {
    final rating = tailor['rating']?.toString() ?? '5.0';
    final experience = tailor['experience']?.toString() ?? '0 Years';
    final imageUrl = tailor['image_url']?.toString() ?? '';
    final name = tailor['name'] ?? '';
    final email = tailor['email'] ?? 'No email registered';
    final phone = tailor['phone'] ?? 'Not provided';
    final specialization = tailor['specialization'] ?? 'General Tailoring';
    final status = tailor['status'] ?? 'Active';
    final isActive = status == 'Active';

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
              content: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFF6A1B9A),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tailor Profile Details',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: const Color(0xFFF3E5F5),
                            backgroundImage: imageUrl.isNotEmpty
                                ? NetworkImage(imageUrl)
                                : null,
                            child: imageUrl.isEmpty
                                ? Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : 'T',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 32,
                                      color: Color(0xFF6A1B9A),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.green.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: isActive
                                    ? Colors.green
                                    : Colors.grey[700],
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            Icons.star_rounded,
                            'Rating',
                            '⭐ $rating',
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            Icons.checkroom_rounded,
                            'Specialization',
                            specialization,
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            Icons.history_rounded,
                            'Experience',
                            experience,
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(
                            Icons.phone_android_rounded,
                            'Phone',
                            phone,
                          ),
                          const SizedBox(height: 12),
                          _buildDetailRow(Icons.email_rounded, 'Email', email),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _showTailorFormDialog(
                                      context,
                                      tailor: tailor,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    size: 16,
                                    color: Color(0xFF6A1B9A),
                                  ),
                                  label: const Text(
                                    'Edit Profile',
                                    style: TextStyle(
                                      color: Color(0xFF6A1B9A),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    side: const BorderSide(
                                      color: Color(0xFF6A1B9A),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF6A1B9A),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text('Close'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showChangePasswordDialog(context, tailor);
                            },
                            icon: const Icon(
                              Icons.lock_reset_rounded,
                              size: 18,
                              color: Colors.orangeAccent,
                            ),
                            label: const Text(
                              'Reset / Change Password',
                              style: TextStyle(
                                color: Colors.orangeAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6A1B9A).withOpacity(0.7)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showChangePasswordDialog(
    BuildContext context,
    Map<String, dynamic> tailor,
  ) {
    final passwordController = TextEditingController();
    final confirmController = TextEditingController();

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
              content: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Color(0xFF6A1B9A),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_reset_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Change Password',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  tailor['name'] ?? '',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildDialogField(
                            Icons.lock_outline_rounded,
                            'New Password',
                            '••••••••',
                            passwordController,
                            obscureText: true,
                          ),
                          const SizedBox(height: 16),
                          _buildDialogField(
                            Icons.lock_outline_rounded,
                            'Confirm New Password',
                            '••••••••',
                            confirmController,
                            obscureText: true,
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
                                  final password = passwordController.text;
                                  final confirm = confirmController.text;
                                  if (password.length < 6) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Password must be at least 6 characters long.',
                                        ),
                                        backgroundColor: Colors.orangeAccent,
                                      ),
                                    );
                                    return;
                                  }
                                  if (password != confirm) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Passwords do not match.',
                                        ),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                    return;
                                  }
                                  try {
                                    /*
                                    await SupabaseService().adminUpdateUserPassword(
                                      tailor['id'].toString(),
                                      password,
                                    );
                                    */
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Password updated successfully!',
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                      Navigator.pop(context);
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Failed to reset password: $e',
                                          ),
                                          backgroundColor: Colors.redAccent,
                                        ),
                                      );
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6A1B9A),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text('Update Password'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
    TextEditingController ctrl, {
    bool readOnly = false,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          readOnly: readOnly,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(
              icon,
              size: 20,
              color: const Color(0xFF6A1B9A).withOpacity(0.5),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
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

  Widget _buildTabChip(String title, int count) {
    final isSelected = _activeTab == title;
    return InkWell(
      onTap: () => setState(() => _activeTab = title),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6A1B9A) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF6A1B9A) : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsView() {
    if (_isRequestsLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(50.0),
          child: CircularProgressIndicator(color: Color(0xFF6A1B9A)),
        ),
      );
    }
    if (_requests.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(50.0),
          child: Text('No pending registration requests.'),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 450,
            mainAxisExtent: 220,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: _requests.length,
          itemBuilder: (context, index) {
            return _buildRequestCard(_requests[index]);
          },
        );
      },
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request) {
    final name = request['name'] ?? '';
    final spec = request['specialization'] ?? '';
    final exp = request['experience'] ?? '';
    final email = request['email'] ?? '';
    final phone = request['phone'] ?? '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFE8F5E9),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'R',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '$spec • $exp',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Email: $email',
                style: TextStyle(color: Colors.grey[700], fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                'Phone: $phone',
                style: TextStyle(color: Colors.grey[700], fontSize: 12),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _rejectRequest(request),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 0.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Reject'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showApproveRequestDialog(context, request),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Approve'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _rejectRequest(Map<String, dynamic> request) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Request?'),
        content: Text(
          'Are you sure you want to reject the application from "${request['name']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // await SupabaseService().updateTailorRequestStatus(request['id'].toString(), 'rejected');
                _loadRequests();
                if (mounted) Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to reject request: $e'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showApproveRequestDialog(
    BuildContext context,
    Map<String, dynamic> request,
  ) {
    final nameController = TextEditingController(text: request['name']);
    final specController = TextEditingController(
      text: request['specialization'],
    );
    final expController = TextEditingController(text: request['experience']);
    final phoneController = TextEditingController(text: request['phone']);
    final emailController = TextEditingController(text: request['email']);
    final passwordController = TextEditingController();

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
              content: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 500),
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
                        color: Colors.green,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.how_to_reg_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          SizedBox(width: 16),
                          Text(
                            'Approve Request',
                            style: TextStyle(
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
                          _buildDialogField(
                            Icons.person_outline_rounded,
                            'Full Name',
                            'e.g. Master Ji',
                            nameController,
                          ),
                          const SizedBox(height: 16),
                          _buildDialogField(
                            Icons.star_outline_rounded,
                            'Specialization',
                            'e.g. Suits, Lehengas',
                            specController,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDialogField(
                                  Icons.history_rounded,
                                  'Experience',
                                  'e.g. 5 Years',
                                  expController,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDialogField(
                                  Icons.phone_iphone_rounded,
                                  'Phone',
                                  '+91',
                                  phoneController,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildDialogField(
                            Icons.alternate_email_rounded,
                            'Email Address (Credentials)',
                            'tailor@ruscfit.com',
                            emailController,
                          ),
                          const SizedBox(height: 16),
                          _buildDialogField(
                            Icons.lock_outline_rounded,
                            'Password (Credentials)',
                            '••••••••',
                            passwordController,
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
                                  if (nameController.text.isNotEmpty &&
                                      emailController.text.isNotEmpty &&
                                      passwordController.text.isNotEmpty) {
                                    try {
                                      /*
                                      // 1. Register Auth credentials
                                      final uid = await SupabaseService()
                                          .registerUserCredentials(
                                        emailController.text.trim(),
                                        passwordController.text,
                                      );

                                      // 2. Create Tailor profile linked via uid
                                      final payload = {
                                        'id': uid,
                                        'name': nameController.text.trim(),
                                        'email': emailController.text.trim(),
                                        'specialization': specController.text.trim(),
                                        'experience': expController.text.trim(),
                                        'status': 'Active',
                                        'rating': 5.0,
                                      };
                                      await SupabaseService().createTailor(payload);

                                      // 3. Mark request as approved
                                      await SupabaseService().updateTailorRequestStatus(
                                          request['id'].toString(), 'approved');
                                      */

                                      _loadTailors();
                                      _loadRequests();

                                      if (mounted) Navigator.pop(context);
                                    } catch (e) {
                                      if (e.toString().contains('23505') ||
                                          e.toString().contains(
                                            'duplicate key',
                                          ) ||
                                          e.toString().contains(
                                            'user_already_exists',
                                          ) ||
                                          e.toString().contains(
                                            'User already registered',
                                          )) {
                                        try {
                                          await SupabaseService()
                                              .updateTailorRequestStatus(
                                                request['id'].toString(),
                                                'approved',
                                              );
                                          _loadTailors();
                                          _loadRequests();
                                          if (mounted) {
                                            Navigator.pop(context);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Tailor was already registered. Request marked as approved.',
                                                ),
                                                backgroundColor: Colors.green,
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                          }
                                          return;
                                        } catch (_) {}
                                      }
                                      String errorMessage =
                                          'Failed to approve request: $e';
                                      if (e.toString().contains(
                                        'over_email_send_rate_limit',
                                      )) {
                                        errorMessage =
                                            'Email rate limit reached. Please disable "Confirm Email" in your Supabase Auth providers dashboard.';
                                      }
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(errorMessage),
                                          backgroundColor: Colors.redAccent,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Name, Email and Password are required.',
                                        ),
                                        backgroundColor: Colors.orangeAccent,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Approve & Register',
                                  style: TextStyle(fontWeight: FontWeight.bold),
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
            ),
          ),
        );
      },
    );
  }
}
