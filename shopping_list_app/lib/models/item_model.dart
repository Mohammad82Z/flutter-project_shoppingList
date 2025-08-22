class Item {
  int? id;
  int listId;          // FK به ShoppingList.id
  String name;
  String category;
  int quantity;
  bool done;

  Item({
    this.id,
    required this.listId,
    required this.name,
    required this.category,
    this.quantity = 1,
    this.done = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'listId': listId,
    'name': name,
    'category': category,
    'quantity': quantity,
    'done': done ? 1 : 0,
  };

  factory Item.fromMap(Map<String, dynamic> m) => Item(
    id: m['id'] as int?,
    listId: m['listId'],
    name: m['name'],
    category: m['category'],
    quantity: m['quantity'],
    done: m['done'] == 1,
  );
}