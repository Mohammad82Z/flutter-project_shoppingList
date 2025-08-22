import 'package:flutter/material.dart';
import 'package:shopping_list_app/db/database_helper.dart';
import 'package:shopping_list_app/models/category_model.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});
  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  List<Category> _cats = [];
  final db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _cats = await db.getCategories();
    if (mounted) setState(() {});
  }

  void _editDialog({Category? cat}) {
    String name = cat?.name ?? '';
    showDialog(
      context: context,
      builder: (dialogCtx) {
        final controller = TextEditingController(text: name);
        return AlertDialog(
          title: Text(cat == null ? 'افزودن' : 'ویرایش'),
          content: TextField(
            controller: controller,
            onChanged: (v) => name = v,
            decoration: const InputDecoration(labelText: 'نام'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('لغو'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (name.trim().isEmpty) return;

                // capture navigator associated with dialog context BEFORE await
                final navigator = Navigator.of(dialogCtx);

                if (cat == null) {
                  await db.createCategory(Category(name: name));
                } else {
                  await db.updateCategory(Category(id: cat.id, name: name));
                }

                if (!mounted) return; // مطمئن می‌شویم ویجت هنوز mount است
                navigator.pop(); // بسته شدن دیالوگ
                await _load(); // بارگذاری مجدد و به‌روزرسانی UI
              },
              child: const Text('ذخیره'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('دسته‌بندی‌ها')),
    body: ListView.builder(
      itemCount: _cats.length,
      itemBuilder: (_, i) {
        final c = _cats[i];
        return ListTile(
          title: Text(c.name),
          onTap: () => _editDialog(cat: c),
          onLongPress: () async {
            await db.deleteCategory(c.id!);
            await _load();
          },
        );
      },
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _editDialog(),
      child: const Icon(Icons.add),
    ),
  );
}
