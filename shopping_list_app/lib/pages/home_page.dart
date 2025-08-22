import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shopping_list_app/db/database_helper.dart';
import 'package:shopping_list_app/models/list_model.dart';
import 'package:shopping_list_app/pages/list_detail_page.dart';
import 'package:shopping_list_app/pages/stats_page.dart';
import 'package:shopping_list_app/pages/categories_page.dart';
import 'package:shopping_list_app/theme_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final db = DatabaseHelper.instance;

  List<ShoppingList> _lists = [];
  final Set<int> _selected = <int>{}; // می‌تونه final باشه، خود مجموعه قابل تغییره
  bool _isGrid = false; // ذخیره/بازیابی با SharedPreferences

  @override
  void initState() {
    super.initState();
    _loadLists();
    _loadViewMode();
  }

  Future<void> _loadLists() async {
    final data = await db.getAllLists();
    if (!mounted) return;
    setState(() => _lists = data);
  }

  Future<void> _loadViewMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _isGrid = prefs.getBool('isGrid') ?? false);
  }

  Future<void> _toggleViewMode() async {
    final prefs = await SharedPreferences.getInstance();
    final next = !_isGrid;
    await prefs.setBool('isGrid', next);
    if (!mounted) return;
    setState(() => _isGrid = next);
  }

  Future<void> _addListDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    // از دیالوگ فقط داده می‌گیریم؛ pop همان‌جا انجام می‌شود و اینجا insert می‌کنیم.
    final result = await showDialog<Map<String, String?>>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('لیست جدید'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'عنوان'),
            ),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'توضیح'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('لغو'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = titleCtrl.text.trim();
              final desc = descCtrl.text.trim();
              Navigator.pop(dialogCtx, {
                'title': title,
                'desc': desc.isEmpty ? null : desc,
              });
            },
            child: const Text('ایجاد'),
          ),
        ],
      ),
    );

    // پس از بستن دیالوگ، اگر عنوان معتبر بود، دیتابیس را به‌روز کن و لیست‌ها را بازخوانی کن.
    if (result != null) {
      final title = (result['title'] ?? '').trim();
      final desc = result['desc'];
      if (title.isNotEmpty) {
        await db.createList(ShoppingList(title: title, description: desc));
        await _loadLists();
      }
    }
  }

  Future<void> _deleteSelected() async {
    // حذف چندتایی بدون pop ناوبری (برای جلوگیری از سیاه‌شدن صفحه)
    for (final id in _selected) {
      await db.deleteList(id);
    }
    _selected.clear();
    await _loadLists();
  }

  PreferredSizeWidget _buildNormalAppBar() {
    return AppBar(
      title: const Text('لیست‌ها'),
      actions: [
        IconButton(
          icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
          tooltip: 'تغییر حالت نمایش',
          onPressed: _toggleViewMode,
        ),
      ],
    );
  }

  PreferredSizeWidget _buildSelectionAppBar() {
    return AppBar(
      title: Text('${_selected.length} انتخاب شده'),
      backgroundColor: Colors.red,
      actions: [
        IconButton(
          icon: const Icon(Icons.delete),
          tooltip: 'حذف انتخابی',
          onPressed: _deleteSelected,
        ),
      ],
    );
  }

  Drawer _buildDrawer() {
    final theme = Provider.of<ThemeProvider>(context); // برای سوییچ تاریک/روشن
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.teal),
            child: Text('منو', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),

          // مطابق منوی قدیمی
          ListTile(
            leading: const Icon(Icons.list),
            title: const Text('لیست‌ها'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('تنظیمات'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('درباره ما'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/about');
            },
          ),

          const Divider(),

          // آیتم‌های جدیدی که اضافه داشتیم؛ اگر نمی‌خوای حذفشون کنم بگو
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('آمار خریدها'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatsPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('مدیریت دسته‌بندی‌ها'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoriesPage()),
              );
            },
          ),

          const Divider(),

          // سوییچ حالت تاریک مثل قبل
          SwitchListTile(
            title: const Text('حالت تاریک'),
            secondary: Icon(theme.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            value: theme.isDarkMode,
            onChanged: (_) => theme.toggleTheme(),
          ),
        ],
      ),
    );
  }

  void _toggleSelect(int id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  Widget _buildListTile(ThemeData tm, ShoppingList l, bool selected) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? Colors.red.withAlpha(50) : tm.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (tm.brightness == Brightness.light)
            BoxShadow(
              color: Colors.black.withAlpha((0.04 * 255).round()),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
        ],
      ),
      child: ListTile(
        title: Text(l.title),
        subtitle: (l.description?.isNotEmpty ?? false) ? Text(l.description!) : null,
      ),
    );
  }

  Widget _buildGridTile(ThemeData tm, ShoppingList l, bool selected) {
    return Container(
      decoration: BoxDecoration(
        color: selected ? Colors.red.withAlpha(50) : tm.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (tm.brightness == Brightness.light)
            BoxShadow(
              color: Colors.black.withAlpha((0.04 * 255).round()),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.title, style: tm.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (l.description?.isNotEmpty ?? false)
            Text(
              l.description!,
              style: tm.textTheme.bodySmall?.copyWith(
                color: tm.colorScheme.onSurface.withAlpha((0.85 * 255).round()),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tm = Theme.of(context);

    return Scaffold(
      appBar: _selected.isEmpty ? _buildNormalAppBar() : _buildSelectionAppBar(),
      drawer: _buildDrawer(),
      body: _lists.isEmpty
          ? const Center(child: Text('لیست خریدی وجود ندارد.\nبرای اضافه کردن روی + کلیک کنید.',
              textAlign: TextAlign.center))
          : _isGrid
              ? GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.2),
                  itemCount: _lists.length,
                  itemBuilder: (ctx, i) {
                    final l = _lists[i];
                    final selected = _selected.contains(l.id);
                    return GestureDetector(
                      onLongPress: () => _toggleSelect(l.id!),
                      onTap: () {
                        if (_selected.isNotEmpty) {
                          _toggleSelect(l.id!);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ListDetailPage(list: l)),
                          ).then((_) => _loadLists());
                        }
                      },
                      child: _buildGridTile(tm, l, selected),
                    );
                  },
                )
              : ListView.builder(
                  itemCount: _lists.length,
                  itemBuilder: (ctx, i) {
                    final l = _lists[i];
                    final selected = _selected.contains(l.id);
                    return GestureDetector(
                      onLongPress: () => _toggleSelect(l.id!),
                      onTap: () {
                        if (_selected.isNotEmpty) {
                          _toggleSelect(l.id!);
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ListDetailPage(list: l)),
                          ).then((_) => _loadLists());
                        }
                      },
                      child: _buildListTile(tm, l, selected),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addListDialog,
        tooltip: 'لیست جدید',
        child: const Icon(Icons.add),
      ),
    );
  }
}
