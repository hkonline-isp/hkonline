import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  // কন্ট্রোলারসমূহ
  final _titleController = TextEditingController();
  final _speedController = TextEditingController();
  final _priceController = TextEditingController();
  final _featuresController = TextEditingController();

  // অ্যাডভান্সড অফার কন্ট্রোলার
  final _offerTitleController = TextEditingController();
  final _offerDescController = TextEditingController();
  final _offerLimitController = TextEditingController();
  final _offerTimeController = TextEditingController();
  final _offerImageUrlController = TextEditingController();

  final _areaNameController = TextEditingController();

  // অফার টাইপ ড্রপডাউন
  String _selectedOfferType = 'Offer';
  final List<String> _offerTypes = ['Urgent', 'Offer', 'Notice'];

  bool _isPopular = false;
  String? _editingPackageId;

  final Color primaryBlue = const Color(0xFF1E3A8A);
  final Color scaffoldBg = const Color(0xFFF8FAFC);

  @override
  void dispose() {
    for (var controller in [
      _titleController, _speedController, _priceController, _featuresController,
      _offerTitleController, _offerDescController, _offerLimitController,
      _offerTimeController, _offerImageUrlController, _areaNameController
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  // --- ডাটা সেভ ফাংশন (Packages) ---
  Future<void> _savePackage() async {
    if (_titleController.text.isEmpty) return;
    try {
      List<String> featuresList = _featuresController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      Map<String, dynamic> packageData = {
        'title': _titleController.text,
        'speed': _speedController.text,
        'price': _priceController.text,
        'isPopular': _isPopular,
        'features': featuresList,
      };
      if (_editingPackageId == null) {
        await FirebaseFirestore.instance.collection('packages').add(packageData);
      } else {
        await FirebaseFirestore.instance.collection('packages').doc(_editingPackageId).update(packageData);
      }
      if (mounted) Navigator.pop(context);
      _showSnackBar("Success!", Colors.green);
    } catch (e) { _showSnackBar("Error: $e", Colors.red); }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: primaryBlue,
          elevation: 2,
          title: const Text("HK ADMIN HUB", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(icon: Icon(Icons.bolt), text: "PACKAGES"),
              Tab(icon: Icon(Icons.shopping_bag), text: "BOOKINGS"),
              Tab(icon: Icon(Icons.local_offer), text: "OFFERS"),
              Tab(icon: Icon(Icons.map), text: "COVERAGE"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildModernList('packages', (data, id, ref) => _buildPackageTile(data, id, ref)),
            _buildBookingsTab(),
            _buildModernList('offers', (data, id, ref) => _buildDetailedOfferTile(data, id, ref)),
            _buildModernList('coverage', (data, id, ref) => _buildSimpleTile(data, id, ref, 'name')),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            backgroundColor: primaryBlue,
            onPressed: () {
              final index = DefaultTabController.of(context).index;
              if (index == 0) _showPackageForm();
              if (index == 2) _showDetailedOfferForm();
              if (index == 3) _showAreaForm();
            },
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // --- অ্যাডভান্সড অফার ফর্ম ---
  void _showDetailedOfferForm() {
    _offerTitleController.clear();
    _offerDescController.clear();
    _offerLimitController.clear();
    _offerTimeController.clear();
    _offerImageUrlController.clear();
    _selectedOfferType = 'Offer';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Create Advanced Offer/Notice", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: _selectedOfferType,
                  decoration: InputDecoration(filled: true, fillColor: Colors.grey[100], border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none)),
                  items: _offerTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (val) => setModalState(() => _selectedOfferType = val!),
                ),
                const SizedBox(height: 12),
                _inputField(_offerTitleController, "Title", Icons.title),
                _inputField(_offerDescController, "Description", Icons.description),
                Row(
                  children: [
                    Expanded(child: _inputField(_offerLimitController, "Limit", Icons.person_add)),
                    const SizedBox(width: 10),
                    Expanded(child: _inputField(_offerTimeController, "Time/Deadline", Icons.timer)),
                  ],
                ),
                _inputField(_offerImageUrlController, "Image URL", Icons.image),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    onPressed: () async {
                      if (_offerTitleController.text.isNotEmpty) {
                        await FirebaseFirestore.instance.collection('offers').add({
                          'type': _selectedOfferType,
                          'title': _offerTitleController.text.trim(),
                          'description': _offerDescController.text.trim(),
                          'limit': _offerLimitController.text.trim(),
                          'time': _offerTimeController.text.trim(),
                          'imageUrl': _offerImageUrlController.text.trim(),
                          'createdAt': FieldValue.serverTimestamp(),
                        });
                        if (mounted) Navigator.pop(context);
                        _showSnackBar("Published Successfully!", Colors.green);
                      }
                    },
                    child: const Text("PUBLISH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- অ্যাডভান্সড অফার টাইল (ইমেজ প্রিভিউসহ) ---
  Widget _buildDetailedOfferTile(Map<String, dynamic> data, String id, DocumentReference ref) {
    Color badgeColor = data['type'] == 'Urgent' ? Colors.red : (data['type'] == 'Notice' ? Colors.orange : Colors.blue);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Chip(label: Text(data['type'] ?? 'Offer', style: const TextStyle(color: Colors.white, fontSize: 10)), backgroundColor: badgeColor, padding: EdgeInsets.zero),
        title: Text(data['title'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Valid: ${data['time'] ?? 'N/A'}"),
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      data['imageUrl'],
                      width: double.infinity, height: 150, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(height: 100, color: Colors.grey[200], child: const Icon(Icons.broken_image, color: Colors.grey)),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(data['description'] ?? '', style: const TextStyle(color: Colors.black87)),
                const SizedBox(height: 5),
                Text("Limit: ${data['limit'] ?? 'Unlimited'}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                Align(alignment: Alignment.centerRight, child: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => ref.delete())),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- প্যাকেজ ফর্ম ---
  void _showPackageForm({Map<String, dynamic>? data, String? id}) {
    if (data != null) {
      _titleController.text = data['title'];
      _speedController.text = data['speed'];
      _priceController.text = data['price'];
      _featuresController.text = (data['features'] as List).join(', ');
      _isPopular = data['isPopular'] ?? false;
      _editingPackageId = id;
    } else {
      _titleController.clear(); _speedController.clear(); _priceController.clear(); _featuresController.clear();
      _isPopular = false; _editingPackageId = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 25, right: 25, top: 25),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(id == null ? "Add New Package" : "Update Package", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _inputField(_titleController, "Title", Icons.title),
                _inputField(_speedController, "Speed", Icons.speed),
                _inputField(_priceController, "Price", Icons.money),
                _inputField(_featuresController, "Features (comma separated)", Icons.list),
                SwitchListTile(
                  title: const Text("Most Popular?"),
                  activeColor: Colors.pinkAccent,
                  value: _isPopular,
                  onChanged: (val) => setModalState(() => _isPopular = val),
                ),
                const SizedBox(height: 15),
                SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: _savePackage,
                  child: const Text("SAVE", style: TextStyle(color: Colors.white)),
                )),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- কভারেজ ফর্ম ---
  void _showAreaForm() {
    _areaNameController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Coverage Area"),
        content: _inputField(_areaNameController, "Area Name", Icons.location_on),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: () async {
            if (_areaNameController.text.isNotEmpty) {
              await FirebaseFirestore.instance.collection('coverage').add({'name': _areaNameController.text.trim()});
              Navigator.pop(context);
            }
          }, child: const Text("Add")),
        ],
      ),
    );
  }

  // --- কমন উইজেট এবং টাইলস ---
  Widget _buildModernList(String col, Widget Function(Map<String, dynamic>, String, DocumentReference) builder) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection(col).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.docs.length,
          itemBuilder: (context, i) {
            var doc = snap.data!.docs[i];
            return builder(doc.data() as Map<String, dynamic>, doc.id, doc.reference);
          },
        );
      },
    );
  }

  Widget _buildPackageTile(Map<String, dynamic> data, String id, DocumentReference ref) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.wifi, color: data['isPopular'] == true ? Colors.pinkAccent : primaryBlue),
        title: Text(data['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("৳${data['price']} - ${data['speed']}"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showPackageForm(data: data, id: id)),
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => ref.delete()),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('bookings').orderBy('time', descending: true).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snap.data!.docs.length,
          itemBuilder: (context, i) {
            var data = snap.data!.docs[i].data() as Map<String, dynamic>;
            return Card(
              child: ExpansionTile(
                title: Text(data['customerName'] ?? "New Order"),
                subtitle: Text(data['phone'] ?? ""),
                children: [
                  ListTile(title: Text("Address: ${data['detailedAddress']}")),
                  ListTile(title: Text("Package: ${data['package']}")),
                  TextButton(onPressed: () => snap.data!.docs[i].reference.delete(), child: const Text("Mark as Done", style: TextStyle(color: Colors.green))),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSimpleTile(Map<String, dynamic> data, String id, DocumentReference ref, String field) {
    return Card(child: ListTile(title: Text(data[field] ?? "Unknown"), trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => ref.delete())));
  }

  Widget _inputField(TextEditingController ctrl, String lbl, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: primaryBlue, size: 20),
          labelText: lbl,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
      ),
    );
  }
}