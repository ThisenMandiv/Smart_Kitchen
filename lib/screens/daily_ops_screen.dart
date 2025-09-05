import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../models/item.dart';

class DailyOpsScreen extends StatefulWidget {
  const DailyOpsScreen({super.key});

  @override
  State<DailyOpsScreen> createState() => _DailyOpsScreenState();
}

class _DailyOpsScreenState extends State<DailyOpsScreen>
    with SingleTickerProviderStateMixin {
  final _itemCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  bool _submitting = false;
  late Future<List<dynamic>> _dailyIssuanceFuture;
  List<Item> _all = [];
  Item? _selected;

  @override
  void initState() {
    super.initState();
    _dailyIssuanceFuture = ApiService.getDailyIssuance();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final items = await ApiService.getAllItems();
      setState(() => _all = items);
    } catch (_) {}
  }

  Future<void> _submit(String action) async {
    final id = _selected?.id;
    final qty = int.tryParse(_qtyCtrl.text.trim());
    if (id == null || qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠ Select an item and enter positive quantity')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      if (action == 'receive') {
        await ApiService.updateStock(id, qty, 'stock_in');
      } else if (action == 'issue') {
        await ApiService.updateStock(id, -qty, 'stock_out');
      } else {
        await ApiService.updateStock(id, qty, 'adjustment');
      }
      _qtyCtrl.clear();
      setState(() {
        _dailyIssuanceFuture = ApiService.getDailyIssuance();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Transaction recorded successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed: $e')),
      );
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 4,
        centerTitle: true,
        title: Text(
          "📦 Daily Operations",
          style: GoogleFonts.poppins(
            color: Colors.redAccent,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Hero animation / Lottie
          Center(
            child: Lottie.asset(
              'assets/warehouse.json', // Add a Lottie file to assets
              height: 160,
              repeat: true,
            ),
          ),

          const SizedBox(height: 10),
          Text(
            'Record Transaction',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          // Autocomplete field styled like the quantity field
          Autocomplete<Item>(
              displayStringForOption: (it) => it.name,
              optionsBuilder: (text) {
                final q = text.text.trim().toLowerCase();
                if (q.isEmpty) return const Iterable<Item>.empty();
                return _all.where((it) => it.name.toLowerCase().contains(q));
              },
              onSelected: (it) {
                setState(() {
                  _selected = it;
                  _itemCtrl.text = it.name;
                });
              },
              fieldViewBuilder: (context, controller, focus, onFieldSubmitted) {
                _itemCtrl.text = controller.text;
                return TextField(
                  controller: controller,
                  focusNode: focus,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Select Item',
                    labelStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide(color: Colors.redAccent.withOpacity(0.4)),
                    ),
                  ),
                );
              },
          ),

          const SizedBox(height: 15),
          // Quantity input field
          TextField(
            controller: _qtyCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Quantity',
              labelStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: Colors.white.withOpacity(0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide(color: Colors.redAccent.withOpacity(0.4)),
              ),
            ),
          ),

          const SizedBox(height: 20),
          // Action buttons with animations
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : () => _submit('receive'),
                  icon: const Icon(Icons.download, color: Colors.white),
                  label: const Text('Receive'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 6,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _submitting ? null : () => _submit('issue'),
                  icon: const Icon(Icons.upload, color: Colors.white),
                  label: const Text('Issue'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 6,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _submitting ? null : () => _submit('adjust'),
                  icon: const Icon(Icons.tune, color: Colors.white),
                  label: const Text('Adjust'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.redAccent.shade200),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),
          Text(
            "📊 Today's Issuance Summary",
            style: GoogleFonts.poppins(
              color: Colors.redAccent,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          // Summary section
          FutureBuilder<List<dynamic>>(
            future: _dailyIssuanceFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Lottie.asset(
                    'assets/loading.json', // Add Lottie loading animation
                    height: 120,
                  ),
                );
              }
              if (snapshot.hasError) {
                return Text(
                  '❌ Failed to load: ${snapshot.error}',
                  style: const TextStyle(color: Colors.redAccent),
                );
              }
              final data = snapshot.data ?? [];
              if (data.isEmpty) {
                return Column(
                  children: [
                    Lottie.asset(
                      'assets/empty.json', // Add empty state animation
                      height: 120,
                    ),
                    const Text(
                      'No issuance today!',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                );
              }

              return Column(
                children: data.map((row) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.redAccent.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      title: Text(
                        row['name'] ?? '',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Category: ${row['category'] ?? '-'}',
                        style: GoogleFonts.poppins(color: Colors.grey.shade400),
                      ),
                      trailing: Text(
                        '${row['total_issued_today'] ?? 0}',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
