import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import 'package:comics_books/screens/sreach_page.dart';
import 'book_detail_page.dart';

class Comic {
  final String id;
  final String coverUrl;
  final String title;

  Comic({required this.id, required this.coverUrl, required this.title});

  factory Comic.fromFirestore(Map<String, dynamic> data, String docId) {
    return Comic(
      id: docId,
      coverUrl: data['coverUrl'] ?? '',
      title: data['title'] ?? '',
    );
  }
}

class DiscoverPage extends StatefulWidget {
  DiscoverPage({Key? key}) : super(key: key);
  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<Comic>> futureRandomComics;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
    futureRandomComics = fetchRandomComics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<List<Comic>> fetchRandomComics() async {
    final snap = await FirebaseFirestore.instance.collection('stories').get();
    final comics =
        snap.docs
            .map((doc) => Comic.fromFirestore(doc.data(), doc.id))
            .toList();

    comics.shuffle(Random());
    return comics.take(20).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        title: const Text(
          'Khám phá',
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
      body: Column(
        children: [
          Container(
            color: Colors.grey[900],
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.yellow[700],
              labelColor: Colors.yellow[700],
              unselectedLabelColor: Colors.white,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: "Đang phát hành"),
                Tab(text: "Sắp phát hành"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                FutureBuilder<List<Comic>>(
                  future: futureRandomComics,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Lỗi tải dữ liệu',
                          style: TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    final comics = snapshot.data ?? [];
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                'assets/img/gintama-banner.png',
                                height: 250,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                            ),
                            child: GridView.count(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: 0.55,
                              children:
                                  comics
                                      .map(
                                        (comic) => _comicCover(
                                          comic.id, // truyền id
                                          comic.coverUrl,
                                          comic.title,
                                        ),
                                      )
                                      .toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Center(
                  child: Text(
                    'Chưa có dữ liệu!',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _comicCover(String id, String asset, String title) {
    final isNetwork = asset.startsWith('http');
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final doc =
            await FirebaseFirestore.instance
                .collection('stories')
                .doc(id)
                .get();
        if (!doc.exists) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Không tìm thấy truyện này')),
          );
          return;
        }
        final data = doc.data()!;
        data['id'] = doc.id;

        String categoryTitle = 'Đang cập nhật';
        if (data['categoryId'] != null &&
            data['categoryId'].toString().isNotEmpty) {
          final catDoc =
              await FirebaseFirestore.instance
                  .collection('categories')
                  .doc(data['categoryId'])
                  .get();
          if (catDoc.exists) {
            categoryTitle = catDoc.data()?['name'] ?? 'Đang cập nhật';
          }
        }
        data['categoryTitle'] = categoryTitle;

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MangaDetailPage(mangaData: data)),
        );
      },

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  isNetwork
                      ? Image.network(
                        asset,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (c, e, s) => Container(
                              color: Colors.grey[800],
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.white38,
                              ),
                            ),
                      )
                      : Image.asset(
                        asset,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (c, e, s) => Container(
                              color: Colors.grey[800],
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.white38,
                              ),
                            ),
                      ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
