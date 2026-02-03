import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CoverageSection extends StatefulWidget {
  const CoverageSection({super.key});

  @override
  State<CoverageSection> createState() => _CoverageSectionState();
}

class _CoverageSectionState extends State<CoverageSection> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          const Text("ACTIVE SERVICE COVERAGE",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1E40AF))),
          const Text("Search and find our network presence in your area",
              style: TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 30),

          // --- সার্চ বার (Error Fixed) ---
          Container(
            constraints: const BoxConstraints(maxWidth: 600), // সরাসরি maxWidth এর বদলে constraints ব্যবহার করা হয়েছে
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search your area (e.g. Amla Para, Sharifpur)...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1E40AF)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = "");
                    })
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 40),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('coverage').snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

              // এলাকা ফিল্টার লজিক
              var allAreas = snapshot.data!.docs;
              var filteredAreas = allAreas.where((doc) {
                String name = (doc.data() as Map<String, dynamic>)['name'].toString().toLowerCase();
                return name.contains(_searchQuery);
              }).toList();

              // ম্যাপের মার্কার তৈরি
              List<Marker> markers = filteredAreas.map((doc) {
                var data = doc.data() as Map<String, dynamic>;
                return Marker(
                  point: LatLng(data['lat']?.toDouble() ?? 24.9200, data['lng']?.toDouble() ?? 89.9400),
                  width: 50,
                  height: 50,
                  child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                );
              }).toList();

              return LayoutBuilder(builder: (context, constraints) {
                bool isMobile = constraints.maxWidth < 900;

                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.center,
                  children: [
                    // --- ম্যাপ ভিউ ---
                    Container(
                      width: isMobile ? constraints.maxWidth : constraints.maxWidth * 0.65,
                      height: 550,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15)],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(25),
                        child: FlutterMap(
                          mapController: _mapController,
                          options: const MapOptions(
                            initialCenter: LatLng(24.9200, 89.9400),
                            initialZoom: 14,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.app',
                            ),
                            MarkerLayer(markers: markers),
                          ],
                        ),
                      ),
                    ),

                    // --- সাইডবার লিস্ট ---
                    _buildSideList(isMobile ? constraints.maxWidth : constraints.maxWidth * 0.3, filteredAreas),
                  ],
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSideList(double width, List<DocumentSnapshot> docs) {
    return Container(
      width: width,
      height: 550,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.list_alt, color: Color(0xFF1E40AF)),
              const SizedBox(width: 10),
              Text("Coverage List (${docs.length})",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const Divider(),
          Expanded(
            child: docs.isEmpty
                ? const Center(child: Text("No area found!", style: TextStyle(color: Colors.red)))
                : ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                var data = docs[index].data() as Map<String, dynamic>;
                double lat = data['lat']?.toDouble() ?? 24.9200;
                double lng = data['lng']?.toDouble() ?? 89.9400;

                return Card(
                  elevation: 0,
                  color: const Color(0xFFF8FAFC),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.wifi, size: 20, color: Colors.blue),
                    title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 12),
                    onTap: () {
                      _mapController.move(LatLng(lat, lng), 16);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}