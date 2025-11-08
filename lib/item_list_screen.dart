import 'package:flutter/material.dart';
import '../sql_helper/database_helper.dart';
import 'add_item_screen.dart';
import 'shared/ui_constants.dart';

// Color Constants
const Color kAccentWarning = Color(0xFFFF9800);    // Orange
const Color kAccentOverdue = Color(0xFFD32F2F);    // Red
const Color kAccentSuccess = Color(0xFF1E90A9);    // Success blue

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> _items = [];
  String _filterStatus = "All"; // Filter: All, Active, Returned

  // State to manage the current navigation index.
  // Assuming 0: Dashboard, 1: Items List (This screen), 2: Settings/Reports
  final int _currentIndex = 1;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _loadItems();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    var data = await DatabaseHelper.getAllItems();
    final now = DateTime.now();
    bool updated = false;

    for (final item in data) {
      try {
        final due = DateTime.tryParse(item['dueDate']?.toString() ?? '');
        if (due != null &&
            due.isBefore(now) &&
            item['status'] != 'Returned' &&
            item['status'] != 'Overdue') {
          await DatabaseHelper.updateItemStatus(item['id'], 'Overdue');
          updated = true;
        }
      } catch (_) {}
    }

    if (updated) data = await DatabaseHelper.getAllItems();
    setState(() => _items = data);
  }

  Future<void> _deleteItem(int id, String itemName) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Delete Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Colors.orange, size: 60),
            const SizedBox(height: 16),
            Text("Are you sure you want to delete '$itemName'?",
                textAlign: TextAlign.center),
            const Text("This action cannot be undone.",
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseHelper.deleteItem(id);
      _loadItems();
    }
  }

  Future<void> _toggleItemStatus(int id, String currentStatus) async {
    final newStatus =
        currentStatus == 'Not Returned' ? 'Returned' : 'Not Returned';
    await DatabaseHelper.updateItemStatus(id, newStatus);
    _loadItems();
  }

  Future<void> _showEditDialog(Map<String, dynamic> item) async {
    final TextEditingController itemNameController =
        TextEditingController(text: item['itemName']?.toString() ?? '');
    final TextEditingController personController =
        TextEditingController(text: item['personName']?.toString() ?? '');
    final TextEditingController studentIdController =
        TextEditingController(text: item['studentId']?.toString() ?? '');
    final TextEditingController contactController =
        TextEditingController(text: item['contact']?.toString() ?? '');
    final TextEditingController notesController =
        TextEditingController(text: item['notes']?.toString() ?? '');
    DateTime due =
        DateTime.tryParse(item['dueDate']?.toString() ?? '') ?? DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: StatefulBuilder(
          builder: (context, setState) => Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Item Details',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  const Text('Item Information',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: itemNameController.text.isEmpty
                        ? null
                        : itemNameController.text,
                    items: const [
                      'HDMI',
                      'Speaker',
                      'Projector Remote',
                      'Projector',
                      'Microphone',
                      'Camera',
                      'Audio Jack',
                      'Projector Screen',
                      'Extension Wire'
                    ]
                        .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => itemNameController.text = v ?? ''),
                    decoration: InputDecoration(
                      labelText: 'Item Name',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Borrower Information',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: personController,
                    decoration: InputDecoration(
                      labelText: 'Borrower Name',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: studentIdController,
                    decoration: InputDecoration(
                      labelText: 'Student ID',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: contactController,
                    decoration: InputDecoration(
                      labelText: 'Contact',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Date Information',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: due,
                        firstDate:
                            DateTime.now().subtract(const Duration(days: 365)),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setState(() => due = picked);
                    },
                    icon: const Icon(Icons.event_available),
                    label: Text('Due: ${due.toString().split(' ')[0]}'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Additional Notes',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E4BA9),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          final data = {
                            'itemName': itemNameController.text,
                            'personName': personController.text,
                            'studentId': studentIdController.text,
                            'contact': contactController.text,
                            'dueDate': due.toIso8601String(),
                            'notes': notesController.text,
                          };
                          await DatabaseHelper.updateItem(item['id'], data);
                          if (context.mounted) {
                            Navigator.pop(context);
                            _loadItems();
                          }
                        },
                        child: const Text('Save Changes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _filterItems() {
    if (_filterStatus == "All") return _items;
    return _items
        .where((i) =>
            i['status'] ==
            (_filterStatus == "Active" ? 'Not Returned' : 'Returned'))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _filterItems();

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
          onRefresh: _loadItems,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                      const Text(
                        "Borrowed Items",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: kTextPrimary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Filter Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Items List",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: kTextPrimary,
                            ),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.filter_list,
                                color: kTextPrimary),
                            position: PopupMenuPosition.under,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            onSelected: (value) =>
                                setState(() => _filterStatus = value),
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                  value: "All", child: Text("All Items")),
                              PopupMenuItem(
                                  value: "Active",
                                  child: Text("Active (Not Returned)")),
                              PopupMenuItem(
                                  value: "Returned",
                                  child: Text("Returned Items")),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      ],
                    ),
                  ),
                ),
                // Items List
                filteredItems.isEmpty
                    ? const SliverFillRemaining(
                        child: Center(child: Text("No items found")),
                      )
                    : SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = filteredItems[index];
                                  String itemName =
                                      item['itemName'] ?? 'Unnamed';
                                  String borrower =
                                      item['personName'] ?? 'Unknown';
                                  String studentId =
                                      item['studentId'] ?? 'N/A';
                                  String status =
                                      item['status'] ?? 'Not Returned';

                                  // Format the due date properly
                                  String dueDate = 'Not set';
                                  if (item['dueDate'] != null) {
                                    try {
                                      final date = DateTime.parse(
                                          item['dueDate']);
                                      dueDate =
                                          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                                    } catch (_) {
                                      dueDate = item['dueDate'] ?? '';
                                    }
                                  }

                                  Color itemStatusColor;
                                  if (status == 'Not Returned') {
                                    itemStatusColor = kAccentWarning;
                                  } else if (status == 'Overdue') {
                                    itemStatusColor = kAccentOverdue;
                                  } else {
                                    itemStatusColor = kAccentSuccess;
                                  }

                                  String statusText =
                                      status == 'Not Returned'
                                          ? 'ACTIVE'
                                          : status.toUpperCase();
                                  IconData statusIcon =
                                      status == 'Not Returned'
                                          ? Icons.pending_actions
                                          : status == 'Overdue'
                                              ? Icons.access_time_filled
                                              : Icons.check_circle_outline;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8.0),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius:
                                            BorderRadius.circular(20.0),
                                        onTap: () =>
                                            _showEditDialog(item),
                                        child: Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(20.0),
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                itemStatusColor.withOpacity(0.1),
                                                Colors.white,
                                              ],
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: itemStatusColor.withOpacity(0.15),
                                                offset: const Offset(0, 8),
                                                blurRadius: 20,
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                  color: itemStatusColor
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Icon(statusIcon,
                                                    color: itemStatusColor,
                                                    size: 24),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      itemName,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 16,
                                                        color: kTextPrimary,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      'Borrowed by: $borrower\nStudent ID: $studentId\nDue: $dueDate',
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w400,
                                                        fontSize: 14,
                                                        color: kTextSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: itemStatusColor
                                                          .withOpacity(0.15),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Text(
                                                      statusText,
                                                      style: TextStyle(
                                                        color: itemStatusColor,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 10,
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      IconButton(
                                                        icon: Icon(
                                                          status ==
                                                                  'Not Returned'
                                                              ? Icons
                                                                  .check_circle_outline
                                                              : Icons
                                                                  .replay_circle_filled_outlined,
                                                          color:
                                                              itemStatusColor,
                                                          size: 20,
                                                        ),
                                                        onPressed: () =>
                                                            _toggleItemStatus(
                                                                item['id'],
                                                                status),
                                                      ),
                                                      IconButton(
                                                        icon: const Icon(
                                                          Icons.delete_outline,
                                                          color:
                                                              kAccentOverdue,
                                                          size: 20,
                                                        ),
                                                        onPressed: () =>
                                                            _deleteItem(
                                                                item['id'],
                                                                itemName),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                            },
                            childCount: filteredItems.length,
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
        floatingActionButton: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: kPrimaryBlue.withAlpha(51),  // 0.2 * 255 ≈ 51
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton(
            backgroundColor: kPrimaryBlue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add, size: 28),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddItemScreen()),
              );
              if (result == true) _loadItems();
            },
          ),
        ),
        floatingActionButtonLocation:
            FloatingActionButtonLocation.centerFloat,
      ),
    );
  }
}
