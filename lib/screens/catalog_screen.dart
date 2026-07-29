import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shoe_provider.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Check if arguments were passed (from search bar or category chip on Home Screen)
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final shoeProvider = Provider.of<ShoeProvider>(context, listen: false);

      if (args is String) {
        // String argument represents search query
        _searchController.text = args;
        shoeProvider.fetchShoes(search: args, category: 'All');
      } else if (args is Map<String, dynamic>) {
        // Map arguments represent category filter
        _selectedCategory = args['category'] ?? 'All';
        shoeProvider.fetchShoes(search: '', category: _selectedCategory);
      } else {
        // No arguments: fetch all
        shoeProvider.fetchShoes(search: '', category: 'All');
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String category) {
    setState(() => _selectedCategory = category);
    Provider.of<ShoeProvider>(context, listen: false).fetchShoes(
      search: _searchController.text.trim(),
      category: category,
    );
  }

  void _onSearchSubmitted(String query) {
    Provider.of<ShoeProvider>(context, listen: false).fetchShoes(
      search: query.trim(),
      category: _selectedCategory,
    );
  }

  @override
  Widget build(BuildContext context) {
    final shoeProvider = Provider.of<ShoeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Sepatu'),
      ),
      body: Column(
        children: [
          // 1. Search Box input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Cari berdasarkan nama atau merk...',
                  hintStyle: const TextStyle(color: Color(0xFF64748B)),
                  prefixIcon: const Icon(Icons.search_outlined, color: Color(0xFF64748B)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Color(0xFF94A3B8)),
                          onPressed: () {
                            _searchController.clear();
                            _onSearchSubmitted('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onSubmitted: _onSearchSubmitted,
                onChanged: (val) {
                  // Instant search toggle
                  setState(() {});
                },
              ),
            ),
          ),

          // 2. Category horizontal slider list
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Running', 'Casual', 'Basketball', 'Sneakers']
                  .map((cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (_) => _onCategorySelected(cat),
                          backgroundColor: const Color(0xFF1E293B),
                          selectedColor: const Color(0xFF6366F1),
                          labelStyle: TextStyle(
                            color: _selectedCategory == cat ? Colors.white : const Color(0xFF94A3B8),
                            fontWeight: FontWeight.bold,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Color(0xFF334155)),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Grid View list of shoes
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => shoeProvider.fetchShoes(
                search: _searchController.text.trim(),
                category: _selectedCategory,
              ),
              child: shoeProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : shoeProvider.shoes.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 100),
                            Center(
                              child: Column(
                                children: [
                                  Icon(Icons.search_off_outlined, size: 64, color: Color(0xFF64748B)),
                                  SizedBox(height: 16),
                                  Text(
                                    'Sepatu tidak ditemukan.',
                                    style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.72,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: shoeProvider.shoes.length,
                          itemBuilder: (ctx, idx) {
                            final shoe = shoeProvider.shoes[idx];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailScreen(shoe: shoe),
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF334155)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Image
                                    Expanded(
                                      child: Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0F172A),
                                          borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(11),
                                          ),
                                          image: DecorationImage(
                                            image: NetworkImage(shoe.imageUrl),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Description details
                                    Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            shoe.brand.toUpperCase(),
                                            style: const TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF6366F1),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            shoe.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Rp ${shoe.price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: Colors.green,
                                            ),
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
        ],
      ),
    );
  }
}
