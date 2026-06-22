import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/category.dart';
import '../models/food.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/action_buttons.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/category_list.dart';
import '../widgets/food_grid.dart';
import '../widgets/form_sheets.dart';
import '../widgets/header_bar.dart';
import '../widgets/bidi_text_field.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _searchController = TextEditingController();
  final _data = DataService.instance;

  List<Category> _categories = [];
  List<Food> _foods = [];
  String _selectedCategory = 'cat-all';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _data.init();
      if (!mounted) return;
      setState(() {
        _categories = _data.categories;
        _foods = _data.foods;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
        _categories = [];
        _foods = [];
      });
    }
  }

  Future<void> _refreshFoods() async {
    setState(() => _loading = true);
    try {
      await _data.refreshFoods(
        categoryId: _selectedCategory,
        search: _searchController.text,
      );
      if (!mounted) return;
      setState(() {
        _categories = _data.categories;
        _foods = _data.foods;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _onSearchChanged() {
    _refreshFoods();
  }

  void _onCategorySelect(String id) {
    setState(() => _selectedCategory = id);
    _refreshFoods();
  }

  Future<void> _afterSave() async {
    await _loadData();
  }

  Future<void> _deleteFood(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('سڕینەوە'),
        content: const Text('دڵنیایت لە سڕینەوەی ئەم خواردنە؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('نەخێر', style: TextStyle(color: AppColors.delete)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('بەڵێ', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _data.deleteFood(id);
      await _refreshFoods();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('هەڵەیەک ڕوویدا: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _loading && _categories.isEmpty && _error == null
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            : _error != null && _categories.isEmpty
                ? _ErrorView(error: _error!, onRetry: _loadData)
                : _buildContent(),
      ),
      bottomNavigationBar: const BottomNavBar(),
    );
  }

  Widget _buildContent() {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const HeaderBar(),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Material(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Icon(Icons.warning_amber, color: Colors.orange.shade800),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'پەیوەندی لاواز — دووبارە هەوڵ بدەرەوە',
                                  style: TextStyle(color: Colors.orange.shade900, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: BidiTextField(
                        controller: _searchController,
                        hintText: 'گەڕان بەدوای خواردن / Search food',
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 22),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: const BorderSide(color: AppColors.primary, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ActionButtons(
                    onAddCategory: () => showAddCategorySheet(context, _afterSave),
                    onAddFood: () => showAddFoodSheet(context, _categories, _afterSave),
                  ),
                  CategoryList(
                    categories: _categories,
                    selectedId: _selectedCategory,
                    onSelect: _onCategorySelect,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: FoodGrid(
                foods: _foods,
                loading: _loading,
                onEdit: (food) => showEditFoodSheet(context, food, _categories, _afterSave),
                onDelete: _deleteFood,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            'ناتوانرێت پەیوەندی بە سێرڤەر بکرێت',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            '${ApiConfig.deviceLabel()} → ${ApiConfig.baseUrl}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          const Text(
            '1. دڵنیابە ئینتەرنێت لە مۆبایلدا کار دەکات\n\n'
            '2. سێرڤەر: blackandwhite-system.com/te\n\n'
            '3. دووبارە هەوڵ بدەرەوە',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.6),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.red.shade700),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('دووبارە هەوڵ بدەرەوە'),
          ),
        ],
      ),
    );
  }
}
