import 'package:flutter/material.dart';
import '../sql_helper/database_helper.dart';
import 'add_item_screen.dart';
import 'package:flutter/services.dart';

// 🎨 Color Palette
const Color kPrimaryBlue = Color(0xFF1E4BA9);
const Color kSecondaryBlue = Color(0xFF366ED8);
const Color kLightBlueBg = Color(0xFFF0F4F8);
const Color kTextPrimary = Color(0xFF121212);
const Color kTextSecondary = Color(0xFF4D4D4D);
const Color kAccentSuccess = Color(0xFF1E90A9);
const Color kAccentWarning = Color(0xFFFF9800);
const Color kAccentOverdue = Color(0xFFD32F2F);

const double kCardRadius = 20.0;

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  int totalBorrowedCount = 0;
  int activeCount = 0;
  int overdueCount = 0;
  String selectedFilter = "All";

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _loadDashboardData();
    selectedFilter = "All";
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final items = await DatabaseHelper.getAllItems();
    final now = DateTime.now();
    
    setState(() {
      totalBorrowedCount = items.length;
      
      // Count active items (Not Returned and not overdue)
      activeCount = items.where((item) {
        if (item['status'] != "Not Returned") return false;
        final due = DateTime.tryParse(item['dueDate']?.toString() ?? '');
        return due != null && !due.isBefore(now);
      }).length;
      
      // Count overdue items (includes both "Overdue" status and items past due date)
      overdueCount = items.where((item) {
        if (item['status'] == "Overdue") return true;
        if (item['status'] != "Not Returned") return false;
        final due = DateTime.tryParse(item['dueDate']?.toString() ?? '');
        return due != null && due.isBefore(now);
      }).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color overdueColor = kAccentOverdue;

    return Theme(
      data: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: kLightBlueBg,
      ),
      child: Scaffold(
        backgroundColor: kLightBlueBg,
        body: RefreshIndicator(
          color: kSecondaryBlue,
          backgroundColor: Colors.white,
          onRefresh: _loadDashboardData,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Dashboard Overview",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: kTextPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Top Summary Cards
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDashboardCard(
                        label: "Total Items",
                        value: totalBorrowedCount.toString(),
                        icon: Icons.inventory_2_outlined,
                        color: kSecondaryBlue,
                      ),
                      _buildDashboardCard(
                        label: "Active",
                        value: activeCount.toString(),
                        icon: Icons.pending_actions_outlined,
                        color: kAccentWarning,
                      ),
                      _buildDashboardCard(
                        label: "Overdue",
                        value: overdueCount.toString(),
                        icon: Icons.warning_amber_outlined,
                        color: kAccentOverdue,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Items Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Items Tracked",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Filter Chips
                  _buildFilterChips(),
                  const SizedBox(height: 24),

                  // Item List
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: DatabaseHelper.getAllItems(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                            child: Padding(
                          padding: EdgeInsets.only(top: 40.0),
                          child: CircularProgressIndicator(color: kPrimaryBlue),
                        ));
                      }

                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.check_circle_outline,
                                    size: 48,
                                    color: kAccentSuccess.withOpacity(0.5)),
                                const SizedBox(height: 10),
                                const Text("No items tracked!",
                                    style: TextStyle(
                                        color: kTextSecondary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        );
                      }

                      final filteredItems = snapshot.data!.where((item) {
                        if (selectedFilter == "All") return true;
                        
                        final due = DateTime.tryParse(item['dueDate']?.toString() ?? '');
                        final now = DateTime.now();
                        final isOverdue = item['status'] == 'Overdue' || 
                            (due != null && due.isBefore(now) && item['status'] == 'Not Returned');
                        
                        switch (selectedFilter) {
                          case "Active":
                            return item['status'] == 'Not Returned' && !isOverdue;
                          case "Overdue":
                            return isOverdue;
                          case "Returned":
                            return item['status'] == 'Returned';
                          default:
                            return false;
                        }
                      }).toList();

                      if (filteredItems.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 50.0),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.filter_list_off,
                                    size: 48,
                                    color: kAccentOverdue.withOpacity(0.5)),
                                const SizedBox(height: 10),
                                Text(
                                  "No items found for '$selectedFilter' filter.",
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: kTextSecondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return Column(
                        children: filteredItems.map((item) {
                          final dueDate = DateTime.parse(item['dueDate']);
                          final now = DateTime.now();
                          final isOverdue = item['status'] == 'Overdue' || 
                              (dueDate.isBefore(now) && item['status'] == 'Not Returned');
                          final itemStatusColor = isOverdue
                              ? overdueColor
                              : (item['status'] == 'Returned'
                                  ? kAccentSuccess
                                  : kAccentWarning);

                          String statusText;
                          IconData statusIcon;
                          
                          if (isOverdue) {
                            statusText = 'OVERDUE';
                            statusIcon = Icons.access_time_filled;
                          } else if (item['status'] == 'Returned') {
                            statusText = 'RETURNED';
                            statusIcon = Icons.check_circle_outline;
                          } else {
                            statusText = 'ACTIVE';
                            statusIcon = Icons.pending_actions;
                          }

                          return _buildListTile(
                            title: item['itemName'] ?? 'Unnamed Item',
                            subtitle:
                                'Borrowed by: ${item['personName']}\nDue: ${dueDate.toString().split(' ')[0]}',
                            icon: statusIcon,
                            iconColor: itemStatusColor,
                            statusText: statusText,
                            statusColor: itemStatusColor,
                            onTap: () async {
                              await showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(kCardRadius / 2),
                                  ),
                                  title: const Text('Item Details'),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Item: ${item['itemName'] ?? 'Unnamed'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 12),
                                        _buildDetailRow(context, 'Borrower',
                                            item['personName']),
                                        _buildDetailRow(context, 'Student ID',
                                            item['studentId']),
                                        _buildDetailRow(context, 'Contact',
                                            item['contact']),
                                        _buildDetailRow(
                                            context,
                                            'Date Borrowed',
                                            item['dateBorrowed']
                                                ?.toString()
                                                .split(' ')[0]),
                                        _buildDetailRow(
                                            context,
                                            'Due Date',
                                            dueDate
                                                .toString()
                                                .split(' ')[0]),
                                        _buildDetailRow(context, 'Status',
                                            item['status'],
                                            valueColor: itemStatusColor),
                                        if (item['notes']?.isNotEmpty == true)
                                          _buildDetailRow(context, 'Notes',
                                              item['notes'],
                                              isLongText: true),
                                      ],
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context),
                                      child: const Text('Close',
                                          style: TextStyle(
                                              color: kTextSecondary)),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => AddItemScreen(
                                              existingItem: item,
                                            ),
                                          ),
                                        );
                                      },
                                      icon:
                                          const Icon(Icons.edit_outlined),
                                      label: const Text('Edit'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: kPrimaryBlue,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, dynamic value,
      {Color? valueColor, bool isLongText = false}) {
    if (value == null || value.toString().isEmpty) return const SizedBox();
    
    // Format date strings if the value is a date
    String displayValue = value.toString();
    if (label.toLowerCase().contains('date') || label.toLowerCase().contains('due')) {
      try {
        final date = DateTime.parse(value.toString());
        displayValue = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      } catch (_) {}
    }
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold, color: kTextPrimary)),
          const SizedBox(height: 4),
          Text(
            displayValue,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: valueColor ?? kTextPrimary,
                fontStyle: isLongText ? FontStyle.italic : FontStyle.normal),
          ),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String statusText,
    required Color statusColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(kCardRadius),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(kCardRadius),
              border:
                  Border.all(color: statusColor.withOpacity(0.2), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: kTextPrimary)),
                      const SizedBox(height: 4),
                      Text(subtitle,
                          style: const TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: kTextSecondary)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(statusText,
                          style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 0.5)),
                    ),
                    const SizedBox(height: 8),
                    const Icon(Icons.chevron_right_outlined,
                        color: kTextSecondary, size: 24),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(kCardRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.1), Colors.white],
            ),
            boxShadow: [
              BoxShadow(
                  color: color.withOpacity(0.15),
                  offset: const Offset(0, 8),
                  blurRadius: 20)
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 28, color: color)),
              const SizedBox(height: 20),
              Text(value,
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: color)),
              const SizedBox(height: 4),
              Text(label,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ["All", "Active", "Overdue", "Returned"];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters
            .map((label) => Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: _buildChip(label),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildChip(String label) {
    final bool isSelected = selectedFilter == label;
    Color chipColor = kPrimaryBlue;
    if (label == 'Overdue') chipColor = kAccentOverdue;
    if (label == 'Returned') chipColor = kAccentSuccess;
    if (label == 'Active') chipColor = kAccentWarning;

    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: () async {
        setState(() => selectedFilter = label);
        await _loadDashboardData();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
              color: isSelected
                  ? chipColor
                  : kTextSecondary.withOpacity(0.3),
              width: 1.0),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: chipColor.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2))
                ]
              : [],
        ),
        child: Text(label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isSelected ? Colors.white : kTextSecondary,
            )),
      ),
    );
  }
}
