import 'package:flutter/material.dart';
import 'package:comics_books/screens/sreach_page.dart';
import 'category_books_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final String description;
  final String coverUrl;
  final int storyCount;

  Category({
    required this.id,
    required this.name,
    required this.description,
    required this.coverUrl,
    required this.storyCount,
  });

  factory Category.fromFirestore(Map<String, dynamic> data, String docId) {
    return Category(
      id: docId,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      coverUrl: data['coverUrl'] ?? '',
      storyCount: data['storyCount'] ?? 0,
    );
  }
}

Future<List<Category>> fetchCategories() async {
  final snapshot =
      await FirebaseFirestore.instance.collection('categories').get();
  return snapshot.docs
      .map((doc) => Category.fromFirestore(doc.data(), doc.id))
      .toList();
}

class CategoriesPage extends StatefulWidget {
  CategoriesPage({Key? key}) : super(key: key);

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        title: const Text(
          'Thể loại',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchBooksPage()),
              );
            },
          ),
        ],
        centerTitle: true,
      ),
      body: FutureBuilder<List<Category>>(
        future: fetchCategories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Lỗi tải danh mục'));

          final categories = snapshot.data ?? [];

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 18),
            itemBuilder: (context, i) {
              final cat = categories[i];
              return SizedBox(
                height: 100,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => CategoryBooksPage(
                              categoryTitle: cat.name,
                              categoryId: cat.id,
                            ),
                      ),
                    );
                  },
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child:
                              cat.coverUrl.isNotEmpty
                                  ? (cat.coverUrl.startsWith('/') ||
                                          cat.coverUrl.startsWith('assets/')
                                      ? Image.asset(
                                        cat.coverUrl.replaceFirst(
                                          RegExp(r'^/'),
                                          '',
                                        ),
                                        fit: BoxFit.cover,
                                      )
                                      : Image.network(
                                        cat.coverUrl,
                                        fit: BoxFit.cover,
                                      ))
                                  : Container(color: Colors.grey[800]),
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.black.withOpacity(0.25),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        top: 20,
                        bottom: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              cat.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                shadows: [
                                  Shadow(
                                    color: Colors.black54,
                                    blurRadius: 2,
                                    offset: Offset(1, 1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            StreamBuilder<QuerySnapshot>(
                              stream:
                                  FirebaseFirestore.instance
                                      .collection('stories')
                                      .where('categoryId', isEqualTo: cat.id)
                                      .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return const Text(
                                    'Đang tải...',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  );
                                }
                                final count = snapshot.data!.docs.length;
                                return Text(
                                  '$count truyện',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black45,
                                        blurRadius: 2,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      // ĐÃ BỎ ICON MŨI TÊN
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
