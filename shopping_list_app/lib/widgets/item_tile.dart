import 'package:flutter/material.dart';
import 'package:shopping_list_app/models/item_model.dart';

typedef ItemToggleCallback = Future<void> Function();
typedef ItemDeleteCallback = Future<void> Function();
/// ویرایش اکنون آیتم را دریافت می‌کند
typedef ItemEditCallback = Future<void> Function(Item item);

class ItemTile extends StatelessWidget {
  final Item item;
  final ItemToggleCallback onToggle;
  final ItemDeleteCallback onDelete;
  final ItemEditCallback? onEdit;

  const ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.cardColor; // استفاده از cardColor برای سازگاری با تم
    final onSurface = theme.colorScheme.onSurface;

    // رنگ ثانویه با آلفای مناسب (به جای withOpacity)
    final secondaryTextColor = onSurface.withAlpha((0.85 * 255).round());

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (theme.brightness == Brightness.light)
            BoxShadow(
              // استفاده از withAlpha برای جلوگیری از هشدار deprecated
              color: Colors.black.withAlpha((0.04 * 255).round()),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
        ],
      ),
      child: ListTile(
        leading: Checkbox(
          value: item.done,
          onChanged: (_) => onToggle(),
        ),
        title: Text(item.name, style: TextStyle(color: onSurface)),
        subtitle: Text(
          'تعداد: ${item.quantity} • ${item.category}',
          style: theme.textTheme.bodySmall?.copyWith(color: secondaryTextColor),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              // حالا هنگام فراخوانی، آیتم را می‌فرستیم
              onPressed: onEdit != null ? () => onEdit!(item) : null,
              tooltip: 'ویرایش',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => onDelete(),
              tooltip: 'حذف',
            ),
          ],
        ),
      ),
    );
  }
}
