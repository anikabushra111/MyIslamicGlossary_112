import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../db/glossary_db.dart';
import '../theme_provider.dart';

class GlossaryPage extends StatefulWidget {
  const GlossaryPage({super.key});
  @override
  State<GlossaryPage> createState() => _GlossaryPageState();
}

class _GlossaryPageState extends State<GlossaryPage> {
  final glossaryDb = GlossaryDatabase();
  final termController = TextEditingController();
  final meaningController = TextEditingController();
  final searchController = TextEditingController();

  String searchQuery = "";
  bool showFavoritesOnly = false;

  void addWord() {
    termController.clear();
    meaningController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          "Add New Word",
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: termController,
                cursorColor: Colors.green,
                decoration: const InputDecoration(
                  labelText: "Term",
                  labelStyle: TextStyle(color: Colors.green),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: meaningController,
                cursorColor: Colors.green,
                decoration: const InputDecoration(
                  labelText: "Meaning",
                  labelStyle: TextStyle(color: Colors.green),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final t = termController.text.trim();
              final m = meaningController.text.trim();
              if (t.isNotEmpty && m.isNotEmpty) {
                await glossaryDb.createWord(t, m);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void editWord(dynamic id, String currentTerm, String currentMeaning) {
    termController.text = currentTerm;
    meaningController.text = currentMeaning;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          "Edit Word",
          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: termController,
                decoration: const InputDecoration(
                  labelText: "Term",
                  labelStyle: TextStyle(color: Colors.green),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: meaningController,
                decoration: const InputDecoration(
                  labelText: "Meaning",
                  labelStyle: TextStyle(color: Colors.green),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final t = termController.text.trim();
              final m = meaningController.text.trim();
              if (t.isNotEmpty && m.isNotEmpty) {
                await glossaryDb.updateWord(id, t, m);
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void toggleFavorite(dynamic id, bool current) async {
    await glossaryDb.updateFavorite(id, !current);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Islamic Glossary"),
        backgroundColor: themeProvider.isDarkMode ? Colors.black : primaryColor,
        actions: [
          IconButton(
            icon: Icon(
              showFavoritesOnly ? Icons.star : Icons.star_border,
              color: Colors.amber,
            ),
            onPressed: () =>
                setState(() => showFavoritesOnly = !showFavoritesOnly),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addWord,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              onChanged: (v) => setState(() => searchQuery = v.toLowerCase()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search words...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: glossaryDb.streamWords(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData)
                  return const Center(
                    child: Text(
                      "No words found",
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                var words = snapshot.data!;
                if (searchQuery.isNotEmpty) {
                  words = words
                      .where(
                        (w) =>
                            w['term'].toString().toLowerCase().contains(
                              searchQuery,
                            ) ||
                            w['meaning'].toString().toLowerCase().contains(
                              searchQuery,
                            ),
                      )
                      .toList();
                }
                if (showFavoritesOnly)
                  words = words.where((w) => w['is_favorite'] == true).toList();
                if (words.isEmpty)
                  return const Center(
                    child: Text(
                      "Add some terms to get started!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                return ListView.builder(
                  itemCount: words.length,
                  itemBuilder: (context, index) {
                    final word = words[index];
                    return Card(
                      color: Theme.of(context).cardColor,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: IconButton(
                          icon: Icon(
                            word['is_favorite'] == true
                                ? Icons.star
                                : Icons.star_border,
                            color: Colors.amber,
                          ),
                          onPressed: () => toggleFavorite(
                            word['id'],
                            word['is_favorite'] ?? false,
                          ),
                        ),
                        title: Text(
                          word['term'],
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          word['meaning'],
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => editWord(
                                word['id'],
                                word['term'],
                                word['meaning'],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () =>
                                  glossaryDb.deleteWord(word['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
