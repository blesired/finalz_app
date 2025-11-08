import 'package:finalz_app/item_list_screen.dart';
import 'package:flutter/material.dart';
import '../sql_helper/database_helper.dart';
import 'shared/ui_constants.dart';
import 'homepage_wrapper.dart';

class AddItemScreen extends StatefulWidget {
  // accept an optional existingItem for editing
  final Map<String, dynamic>? existingItem;
  const AddItemScreen({super.key, this.existingItem});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // List of available items sorted alphabetically
  final List<String> _availableItems = [
    'Audio Jack',
    'Camera',
    'Extension Wire',
    'HDMI',
    'Microphone',
    'Projector',
    'Projector Remote',
    'Projector Screen',
    'Speaker'
  ].map((e) => e.trim()).toList();

  final int _stockPerItem = 10;

  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _studentNameController = TextEditingController();
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime _dateBorrowed = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));

  Map<String, int> _borrowedCounts = {};

  bool get isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // If editing, prefill the fields from existingItem
    if (isEditing) {
      final existing = widget.existingItem!;
      _itemNameController.text = (existing['itemName']?.toString() ?? '');
      _studentNameController.text = (existing['personName']?.toString() ?? '');
      _studentIdController.text = (existing['studentId']?.toString() ?? '');
      _contactController.text = (existing['contact']?.toString() ?? '');
      _notesController.text = (existing['notes']?.toString() ?? '');

      // parse ISO strings if present
      try {
        final borrowedStr = existing['dateBorrowed']?.toString();
        if (borrowedStr != null && borrowedStr.isNotEmpty) {
          _dateBorrowed = DateTime.tryParse(borrowedStr) ?? DateTime.now();
        }
      } catch (_) {}

      try {
        final dueStr = existing['dueDate']?.toString();
        if (dueStr != null && dueStr.isNotEmpty) {
          _dueDate = DateTime.tryParse(dueStr) ?? DateTime.now().add(const Duration(days: 7));
        }
      } catch (_) {}
    }

    // Load counts after animation setup
    _loadBorrowedCounts();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _itemNameController.dispose();
    _studentNameController.dispose();
    _studentIdController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadBorrowedCounts() async {
    final items = await DatabaseHelper.getAllItems();
    final counts = <String, int>{};

    for (String item in _availableItems) {
      counts[item] = 0;
    }

    for (final item in items) {
      if (item['status'] == 'Not Returned' || item['status'] == 'Overdue') {
        final itemName = (item['itemName']?.toString() ?? '').trim();
        if (_availableItems.contains(itemName)) {
          counts[itemName] = (counts[itemName] ?? 0) + 1;
        }
      }
    }

    if (mounted) setState(() => _borrowedCounts = counts);
  }

  Future<void> _saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final data = {
        'itemName': _itemNameController.text.trim(),
        'personName': _studentNameController.text.trim(),
        'studentId': _studentIdController.text.trim(),
        'contact': _contactController.text.trim(),
        'dateBorrowed': _dateBorrowed.toIso8601String(),
        'dueDate': _dueDate.toIso8601String(),
        'notes': _notesController.text.trim(),
        // If editing, preserve existing status; otherwise new item defaults to Not Returned
        if (isEditing && widget.existingItem!['status'] != null)
          'status': widget.existingItem!['status']
        else
          'status': 'Not Returned',
      };

      if (isEditing) {
        // Update existing
        final id = widget.existingItem!['id'];
        await DatabaseHelper.updateItem(id, data);
      } else {
        // Add new
        await DatabaseHelper.addItem(
          data['itemName'],
          data['personName'],
          data['studentId'],
          data['contact'],
          data['dateBorrowed'],
          data['dueDate'],
          data['notes'],
        );
      }

      // Reload counts after successful save
      await _loadBorrowedCounts();

      if (!mounted) return;

      // Clear form fields after saving (only if not editing)
      if (!isEditing) {
        setState(() {
          _itemNameController.clear();
          _studentNameController.clear();
          _studentIdController.clear();
          _contactController.clear();
          _notesController.clear();
          _dateBorrowed = DateTime.now();
          _dueDate = DateTime.now().add(const Duration(days: 7));
        });
      }

      // Show success dialog, then navigate back to the item list tab inside HomepageWrapper
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.green, size: 60),
              const SizedBox(height: 16),
              Text(isEditing ? "Updated!" : "Success!",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                isEditing ? "Item has been updated successfully" : "Item has been added successfully",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  Navigator.pop(context); // Close the dialog
                  // Navigate back into HomepageWrapper showing the Items tab
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomepageWrapper(initialIndex: 1)),
                  );
                },
                child: const Text("OK"),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving item: $e')),
        );
      }
    }
  }

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _dateBorrowed : _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _dateBorrowed = picked;
          _dueDate = picked.add(const Duration(days: 7));
        } else {
          _dueDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kLightBlueBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          isEditing ? "Edit Item" : "Add New Item",
          style: const TextStyle(
            color: kTextPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 24,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAddItemForm(),
                const SizedBox(height: 16),
                _buildStockStatusCard(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddItemForm() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.0),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kSecondaryBlue.withOpacity(0.1), Colors.white],
        ),
        boxShadow: [
          BoxShadow(
            color: kSecondaryBlue.withOpacity(0.15),
            offset: const Offset(0, 8),
            blurRadius: 20,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                "Item Details",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextPrimary),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _itemNameController.text.isEmpty ? null : _itemNameController.text,
                decoration: InputDecoration(
                  labelText: 'Item Name',
                  filled: true,
                  fillColor: Colors.white,
                  labelStyle: const TextStyle(color: kTextSecondary),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: _availableItems.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                validator: (v) => v == null || v.isEmpty ? 'Select an item' : null,
                onChanged: (v) => setState(() => _itemNameController.text = v ?? ''),
              ),
              const SizedBox(height: 12),
              _buildTextField(controller: _studentNameController, label: "Student Name", validator: (v) => v == null || v.isEmpty ? "Enter student name" : null),
              const SizedBox(height: 12),
              _buildTextField(controller: _studentIdController, label: "Student ID", validator: (v) => v == null || v.isEmpty ? "Enter student ID" : null),
              const SizedBox(height: 12),
              _buildTextField(controller: _contactController, label: "Contact Number", validator: (v) => v == null || v.isEmpty ? "Enter contact number" : null),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => _selectDate(true),
                      icon: const Icon(Icons.calendar_today),
                      label: Text('Borrowed: ${_dateBorrowed.toString().split(' ')[0]}'),
                    ),
                  ),
                  Expanded(
                    child: TextButton.icon(
                      onPressed: () => _selectDate(false),
                      icon: const Icon(Icons.event_available),
                      label: Text('Due: ${_dueDate.toString().split(' ')[0]}'),
                    ),
                  ),
                ],
              ),
              _buildTextField(controller: _notesController, label: "Notes (Optional)", maxLines: 2),
              const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: kPrimaryBlue.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _saveItem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryBlue,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      isEditing ? "Save Changes" : "Save Item",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStockStatusCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.0),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryBlue.withOpacity(0.1), Colors.white],
        ),
        boxShadow: [
          BoxShadow(
            color: kPrimaryBlue.withOpacity(0.15),
            offset: const Offset(0, 8),
            blurRadius: 20,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Item Availability",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kTextPrimary),
            ),
            const SizedBox(height: 16),
            Table(
              border: TableBorder.all(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
              columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey.shade100),
                  children: const [
                    Padding(padding: EdgeInsets.all(12.0), child: Text('Item', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(12.0), child: Text('Available', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                    Padding(padding: EdgeInsets.all(12.0), child: Text('Borrowed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                  ],
                ),
                ..._availableItems.map((item) {
                  final borrowed = _borrowedCounts[item] ?? 0;
                  final available = _stockPerItem - borrowed;
                  final isLow = available <= 2;

                  return TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.all(12.0), child: Text(item)),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Text(
                          '$available',
                          style: TextStyle(
                            color: isLow ? Colors.red : const Color.fromARGB(255, 30, 144, 34),
                            fontWeight: isLow ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      Padding(padding: const EdgeInsets.all(12.0), child: Text('$borrowed')),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    int? maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, kLightBlueBg.withOpacity(0.5)],
          ),
          boxShadow: [
            BoxShadow(
              color: kPrimaryBlue.withOpacity(0.1),
              offset: const Offset(0, 2),
              blurRadius: 8,
            ),
          ],
        ),
        child: TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 16,
            color: kTextPrimary,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(
              color: kTextSecondary.withOpacity(0.8),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: Colors.transparent,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: kPrimaryBlue.withOpacity(0.1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: kPrimaryBlue.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kPrimaryBlue, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: kAccentOverdue.withOpacity(0.8)),
            ),
          ),
        ),
      ),
    );
  }
}
