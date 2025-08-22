// lib/pages/list_detail_page.dart

import 'package:flutter/material.dart';
import 'package:shopping_list_app/models/list_model.dart';
import 'package:shopping_list_app/models/item_model.dart';
import 'package:shopping_list_app/db/database_helper.dart';
import 'package:shopping_list_app/widgets/item_tile.dart';

/// صفحه جزئیات لیست — نمایش، افزودن، و ویرایش آیتم‌ها
class ListDetailPage extends StatefulWidget {
  final ShoppingList list;
  const ListDetailPage({super.key, required this.list});

  @override
  State<ListDetailPage> createState() => _ListDetailPageState();
}

class _ListDetailPageState extends State<ListDetailPage> {
  List<Item> _items = [];
  final db = DatabaseHelper.instance;

  // نگهداری عنوان و توضیح به‌صورت محلی تا در صفحه جاری بتوانیم تغییرات آن‌ها را نشان دهیم
  late String _title;
  String? _description;

  @override
  void initState() {
    super.initState();
    _title = widget.list.title;
    _description = widget.list.description;
    _refreshItems();
  }

  Future<void> _refreshItems() async {
    final items = await db.getItemsByList(widget.list.id!);
    if (!mounted) return;
    setState(() => _items = items);
  }

  /// نمایش دیالوگ افزودن آیتم — دیالوگ فقط داده را بازمی‌گرداند، عملیات DB بیرون از آن انجام می‌شود
  Future<void> _showAddItemDialog() async {
    String name = '';
    int quantity = 1;
    String category = 'خواربار';
    final categories = ['خواربار', 'لباس', 'کتاب', 'دیگر'];

    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('افزودن آیتم'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'نام آیتم'),
                    onChanged: (v) => name = v,
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'تعداد'),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => quantity = int.tryParse(v) ?? 1,
                  ),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'دسته‌بندی'),
                    value: category,
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => category = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(null),
                  child: const Text('لغو'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (name.trim().isEmpty) return;
                    Navigator.of(dialogCtx).pop({
                      'name': name,
                      'quantity': quantity,
                      'category': category,
                    });
                  },
                  child: const Text('افزودن'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;

    await db.createItem(Item(
      listId: widget.list.id!,
      name: result['name'] as String,
      category: result['category'] as String,
      quantity: result['quantity'] as int,
    ));

    if (!mounted) return;
    await _refreshItems();
  }

  /// نمایش دیالوگ ویرایش آیتم — مشابه الگوی بالا
  Future<void> _showEditItemDialog(Item item) async {
    String name = item.name;
    int quantity = item.quantity;
    String category = item.category;
    final categories = ['خواربار', 'لباس', 'کتاب', 'دیگر'];

    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('ویرایش آیتم'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: TextEditingController(text: name),
                    decoration: const InputDecoration(labelText: 'نام آیتم'),
                    onChanged: (v) => name = v,
                  ),
                  TextField(
                    controller: TextEditingController(text: quantity.toString()),
                    decoration: const InputDecoration(labelText: 'تعداد'),
                    keyboardType: TextInputType.number,
                    onChanged: (v) => quantity = int.tryParse(v) ?? 1,
                  ),
                  DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(labelText: 'دسته‌بندی'),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => category = v);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(null),
                  child: const Text('لغو'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (name.trim().isEmpty) return;
                    Navigator.of(dialogCtx).pop({
                      'name': name,
                      'quantity': quantity,
                      'category': category,
                    });
                  },
                  child: const Text('ذخیره'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;

    final updated = Item(
      id: item.id,
      listId: item.listId,
      name: result['name'] as String,
      category: result['category'] as String,
      quantity: result['quantity'] as int,
      done: item.done,
    );

    await db.updateItem(updated);
    if (!mounted) return;
    await _refreshItems();
  }

  /// دیالوگ ویرایش خودِ لیست (عنوان و توضیح)
  Future<void> _showEditListDialog() async {
    String title = _title;
    String description = _description ?? '';
    final result = await showDialog<Map<String, String>?>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('ویرایش لیست'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: TextEditingController(text: title),
                decoration: const InputDecoration(labelText: 'عنوان'),
                onChanged: (v) => title = v,
              ),
              TextField(
                controller: TextEditingController(text: description),
                decoration: const InputDecoration(labelText: 'توضیح (اختیاری)'),
                onChanged: (v) => description = v,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(null),
              child: const Text('لغو'),
            ),
            ElevatedButton(
              onPressed: () {
                if (title.trim().isEmpty) return;
                Navigator.of(dialogCtx).pop({'title': title.trim(), 'description': description.trim()});
              },
              child: const Text('ذخیره'),
            ),
          ],
        );
      },
    );

    if (result == null) return;

    final updatedList = ShoppingList(
      id: widget.list.id,
      title: result['title'] ?? _title,
      description: (result['description']?.isEmpty ?? true) ? null : result['description'],
    );

    await db.updateList(updatedList);

    if (!mounted) return;
    // به‌روز کردن متغیرهای محلی برای نمایش فوری در همین صفحه
    setState(() {
      _title = updatedList.title;
      _description = updatedList.description;
    });
  }

  /// دیالوگ تأیید حذف لیست و در صورت تأیید حذف و بستن صفحه
  Future<void> _confirmAndDeleteList() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          title: const Text('حذف لیست'),
          content: const Text('این لیست حذف شود؟'),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogCtx).pop(false), child: const Text('لغو')),
            ElevatedButton(onPressed: () => Navigator.of(dialogCtx).pop(true), child: const Text('حذف')),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await db.deleteList(widget.list.id!);
      if (!mounted) return;
      // بازگشت به صفحه قبلی و اطلاع‌رسانی (true) که لیست حذف شده
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showEditListDialog,
            tooltip: 'ویرایش لیست',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmAndDeleteList,
            tooltip: 'حذف لیست',
          ),
        ],
      ),
      body: _items.isEmpty
          ? const Center(child: Text('آیتمی در لیست وجود ندارد'))
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (_, i) => ItemTile(
                item: _items[i],
                onToggle: () async {
                  _items[i].done = !_items[i].done;
                  await db.updateItem(_items[i]);
                  await _refreshItems();
                },
                onDelete: () async {
                  await db.deleteItem(_items[i].id!);
                  await _refreshItems();
                },
                onEdit: (itm) async {
                  await _showEditItemDialog(itm);
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
