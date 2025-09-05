import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/item.dart';
import '../services/api_service.dart';
import '../widgets/item_card.dart';
import 'add_item_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // -------------------------------
  // Variables & Controllers
  // -------------------------------
  List<Item> _items = [];
  List<Item> _filtered = [];
  bool _isLoading = true;
  String _selectedFilter = 'All';
  final TextEditingController _searchCtrl = TextEditingController();

  // -------------------------------
  // Lifecycle
  // -------------------------------
  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  // -------------------------------
  // Data Loading & Filtering
  // -------------------------------
  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final items = await ApiService.getAllItems();
      setState(() {
        _items = items;
        _filtered = items;
      });
    } catch (e) {
      _showErrorSnackBar('Failed to load items: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      _filtered = _items.where((item) {
        final matchesSearch = q.isEmpty ||
            item.name.toLowerCase().contains(q) ||
            (item.category ?? '').toLowerCase().contains(q) ||
            (item.supplier ?? '').toLowerCase().contains(q);

        final matchesCategory = _selectedFilter == 'All' ||
            (item.category ?? '').toLowerCase() ==
                _selectedFilter.toLowerCase();

        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  void _selectFilter(String filter) {
    setState(() => _selectedFilter = filter);
    _applyFilter(_searchCtrl.text);
  }

  List<String> get _categories {
    final categories = _items
        .map((item) => item.category)
        .whereType<String>()
        .toSet()
        .toList();
    categories.sort();
    return ['All', ...categories];
  }

  int get _lowStockCount =>
      _items.where((item) => item.quantity <= 5).length;

  // -------------------------------
  // Snackbar Helper
  // -------------------------------
  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning, color: Colors.amber),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF2C2C2C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // -------------------------------
  // Logout Function
  // -------------------------------
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    ApiService.setToken(null);
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    }
  }

  // -------------------------------
  // UI Builders
  // -------------------------------
  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildQuickStatsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2C2C2C), Color(0xFF1C1C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.inventory_2_rounded,
            label: 'Total Items',
            value: '${_items.length}',
            color: Colors.blue,
          ),
          Container(height: 40, width: 1, color: Colors.white12),
          _buildStatItem(
            icon: Icons.warning_rounded,
            label: 'Low Stock',
            value: '$_lowStockCount',
            color: Colors.amber,
          ),
          Container(height: 40, width: 1, color: Colors.white12),
          _buildStatItem(
            icon: Icons.category_rounded,
            label: 'Categories',
            value: '${_categories.length - 1}', // Exclude 'All'
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1C),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchCtrl,
        onChanged: _applyFilter,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          hintText: 'Search items, categories, suppliers...',
          hintStyle: TextStyle(color: Colors.white54),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.white54),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedFilter;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              selected: isSelected,
              label: Text(
                category,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              onSelected: (_) => _selectFilter(category),
              backgroundColor: const Color(0xFF1C1C1C),
              selectedColor: Colors.redAccent,
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color:
                      isSelected ? Colors.redAccent : Colors.white24,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/loading.json', height: 120),
            const SizedBox(height: 16),
            const Text(
              'Loading inventory...',
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset('assets/empty.json', height: 200),
            const SizedBox(height: 16),
            Text(
              _items.isEmpty
                  ? 'No items in inventory'
                  : 'No items match your search',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _items.isEmpty
                  ? 'Add your first item to get started'
                  : 'Try adjusting your search or filters',
              style: const TextStyle(color: Colors.white38, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemList() {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              child: ItemCard(
                item: _filtered[index],
                onItemUpdated: _loadItems,
                onItemDeleted: _loadItems,
              ),
            );
          },
          childCount: _filtered.length,
        ),
      ),
    );
  }

  // -------------------------------
  // Main Build
  // -------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: CustomScrollView(
        slivers: [
          // Modern Sliver App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0A0A0A),
            elevation: 0,
            flexibleSpace: const FlexibleSpaceBar(
              title: Text(
                'Kitchen Inventory',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            actions: [
              _buildLowStockIcon(),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout_rounded, color: Colors.white70),
                onPressed: _logout,
              ),
            ],
          ),

          // Quick Stats
          SliverToBoxAdapter(child: _buildQuickStatsCard()),

          // Search Bar
          SliverToBoxAdapter(child: _buildSearchBar()),

          // Category Chips
          SliverToBoxAdapter(child: _buildCategoryChips()),

          // Content based on state
          if (_isLoading)
            _buildLoadingState()
          else if (_filtered.isEmpty)
            _buildEmptyState()
          else
            _buildItemList(),
        ],
      ),

      // Floating Add Button
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.redAccent,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddItemScreen(onItemAdded: _loadItems),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          "Add Item",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // -------------------------------
  // Low Stock Icon with Badge
  // -------------------------------
  Widget _buildLowStockIcon() {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          IconButton(
            tooltip: 'Low Stock Alert',
            icon: const Icon(Icons.warning_amber_rounded, color: Colors.amber),
            onPressed: () {
              // TODO: Show low stock items dialog
            },
          ),
          if (_lowStockCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  '$_lowStockCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
