import 'package:flutter/material.dart';
import 'widgets/mock_map_view.dart';
import 'widgets/item_list_view.dart';
import '../../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = '전체';
  String _searchQuery = '';
  bool _isMapView = true; // true = Map, false = List
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _categories = [
    {'name': '전체', 'icon': Icons.grid_view},
    {'name': '공구', 'icon': Icons.build},
    {'name': '캠핑', 'icon': Icons.terrain},
    {'name': '생활가전', 'icon': Icons.electrical_services},
    {'name': '육아', 'icon': Icons.child_friendly},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            const Icon(Icons.location_on, color: AppTheme.primaryForest, size: 22),
            const SizedBox(width: 6),
            const Text(
              '역삼1동',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600, size: 20),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: InputDecoration(
                hintText: '어떤 물건이 필요하세요?',
                prefixIcon: const Icon(Icons.search, color: AppTheme.primaryForest),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
            ),
          ),

          // 2. View Mode Switch (Map / List Toggle)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isMapView = true;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _isMapView ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _isMapView
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.map,
                              size: 18,
                              color: _isMapView ? AppTheme.primaryForest : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '지도',
                              style: TextStyle(
                                fontWeight: _isMapView ? FontWeight.bold : FontWeight.normal,
                                color: _isMapView ? AppTheme.primaryForest : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isMapView = false;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: !_isMapView ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: !_isMapView
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.list,
                              size: 18,
                              color: !_isMapView ? AppTheme.primaryForest : Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '목록',
                              style: TextStyle(
                                fontWeight: !_isMapView ? FontWeight.bold : FontWeight.normal,
                                color: !_isMapView ? AppTheme.primaryForest : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. Category Selector Slider
          SizedBox(
            height: 56,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final isSelected = _selectedCategory == cat['name'];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                  child: FilterChip(
                    label: Text(cat['name']),
                    avatar: Icon(
                      cat['icon'],
                      size: 14,
                      color: isSelected ? Colors.white : AppTheme.primaryForest,
                    ),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        _selectedCategory = cat['name'];
                      });
                    },
                    selectedColor: AppTheme.primaryForest,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.primaryForest,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                    ),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppTheme.primaryForest, width: 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
          ),

          // 4. Main View Area (Map or List)
          Expanded(
            child: _isMapView
                ? MockMapView(
                    selectedCategory: _selectedCategory,
                    searchQuery: _searchQuery,
                  )
                : ItemListView(
                    selectedCategory: _selectedCategory,
                    searchQuery: _searchQuery,
                  ),
          ),
        ],
      ),
    );
  }
}
