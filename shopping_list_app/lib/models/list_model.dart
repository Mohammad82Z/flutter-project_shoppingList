class ShoppingList {
  final int? id;
  final String title;
  final String? description;
  final String? dueDate;
  final bool pinned; // جدید

  ShoppingList({
    this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.pinned = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'dueDate': dueDate,
        'pinned': pinned ? 1 : 0,
      };

  factory ShoppingList.fromMap(Map<String, dynamic> m) => ShoppingList(
        id: m['id'] as int?,
        title: m['title'] as String,
        description: m['description'] as String?,
        dueDate: m['dueDate'] as String?,
        pinned: (m['pinned'] ?? 0) == 1,
      );

  // helper برای ساخت کپی با تغییرات (useful)
  ShoppingList copyWith({
    int? id,
    String? title,
    String? description,
    String? dueDate,
    bool? pinned,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      pinned: pinned ?? this.pinned,
    );
  }
}
