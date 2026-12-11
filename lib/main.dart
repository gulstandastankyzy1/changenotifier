import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TodoListModel extends ChangeNotifier {
  final List<String> _items = ['Повторить ChangeNotifierProvider'];

  List<String> get items => List.unmodifiable(_items);

  void addItem(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _items.add(trimmed);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }
}

final todoListProvider = ChangeNotifierProvider<TodoListModel>((ref) {
  return TodoListModel();
});

void main() {
  runApp(
    const ProviderScope(
      child: MaterialApp(home: ChangeNotifierRiverpodScreen()),
    ),
  );
}

class ChangeNotifierRiverpodScreen extends ConsumerStatefulWidget {
  const ChangeNotifierRiverpodScreen({super.key});

  @override
  ConsumerState<ChangeNotifierRiverpodScreen> createState() =>
      _ChangeNotifierRiverpodScreenState();
}

class _ChangeNotifierRiverpodScreenState
    extends ConsumerState<ChangeNotifierRiverpodScreen> {
  final TextEditingController _controller = TextEditingController();

  void _submit() {
    ref.read(todoListProvider).addItem(_controller.text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todoModel = ref.watch(todoListProvider);

    return Scaffold(
      appBar: AppBar(title: Text('18.5 ChangeNotifierProvider (${todoModel.items.length})')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Новый пункт списка',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Добавить'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: todoModel.items.length,
                itemBuilder: (context, index) {
                  final item = todoModel.items[index];
                  return Card(
                    child: ListTile(
                      title: Text(item),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          ref.read(todoListProvider).removeAt(index);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}