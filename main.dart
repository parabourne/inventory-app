import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Inventar Tətbiqi',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          secondary: Colors.black,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          secondary: Colors.white,
          onPrimary: Colors.black,
          onSecondary: Colors.black,
          surface: Colors.black,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const InventoryHomePage(),
    );
  }
}

class InventoryItem {
  final String name;
  final int quantity;
  final String note;

  InventoryItem({
    required this.name,
    required this.quantity,
    required this.note,
  });
}

class InventoryHomePage extends StatefulWidget {
  const InventoryHomePage({super.key});

  @override
  State<InventoryHomePage> createState() => _InventoryHomePageState();
}

class _InventoryHomePageState extends State<InventoryHomePage> {
  final List<InventoryItem> _items = [];

  void _openItemDialog({InventoryItem? item, int? index}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final quantityController =
        TextEditingController(text: item?.quantity.toString() ?? '1');
    final noteController = TextEditingController(text: item?.note ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor:
              Theme.of(context).scaffoldBackgroundColor,
          title: Text(
            item == null ? 'Yeni inventar' : 'Inventarı redaktə et',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Adı'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Say'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Qeyd'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Ləğv et'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;

                final qty = int.tryParse(quantityController.text) ?? 1;
                final note = noteController.text.trim();

                final newItem = InventoryItem(
                  name: name,
                  quantity: qty,
                  note: note,
                );

                setState(() {
                  if (item == null) {
                    _items.add(newItem);
                  } else if (index != null) {
                    _items[index] = newItem;
                  }
                });

                Navigator.pop(context);
              },
              child: Text(item == null ? 'Əlavə et' : 'Yenilə'),
            )
          ],
        );
      },
    );
  }

  void _delete(int index) {
    setState(() => _items.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inventar (Ağ-Qara)"),
        centerTitle: true,
      ),
      body: _items.isEmpty
          ? Center(
              child: Text(
                'Hələ inventar əlavə etməmisən.\nAşağıdakı + düyməsinə bas 😊',
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Dismissible(
                  key: ValueKey(index),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _delete(index),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: textColor.withOpacity(0.3)),
                    ),
                    title: Text(item.name,
                        style: TextStyle(color: textColor)),
                    subtitle: item.note.isNotEmpty
                        ? Text(item.note,
                            style: TextStyle(color: textColor))
                        : null,
                    leading: CircleAvatar(
                      backgroundColor: Colors.transparent,
                      foregroundColor: textColor,
                      child: Text(item.quantity.toString()),
                    ),
                    onTap: () => _openItemDialog(item: item, index: index),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openItemDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
