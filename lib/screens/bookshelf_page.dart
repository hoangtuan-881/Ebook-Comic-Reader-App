import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'book_detail_page.dart';

class Story {
  final String id;
  final String title;
  final String coverUrl;
  final String chapter;

  Story({
    required this.id,
    required this.title,
    required this.coverUrl,
    required this.chapter,
  });

  factory Story.fromFirestore(Map<String, dynamic> data, String docId) {
    String chapter = '';
    if (data['chapters'] != null && (data['chapters'] as List).isNotEmpty) {
      final chapters = data['chapters'] as List;
      final lastChapter = chapters.last;
      final chapterTitle = lastChapter['chapterTitle'] ?? '';
      final chapterNumber =
          RegExp(r'\d+').firstMatch(chapterTitle)?.group(0) ?? '';
      chapter = chapterNumber.isNotEmpty ? 'Ch. $chapterNumber' : chapterTitle;
    }
    return Story(
      id: docId,
      title: data['title'] ?? '',
      coverUrl: data['coverUrl'] ?? '',
      chapter: chapter,
    );
  }
}

Future<List<Story>> fetchStoriesByIds(List<String> storyIds) async {
  if (storyIds.isEmpty) return [];
  final stories = <Story>[];
  for (var i = 0; i < storyIds.length; i += 10) {
    final batch = storyIds.sublist(
      i,
      i + 10 > storyIds.length ? storyIds.length : i + 10,
    );
    final snap =
        await FirebaseFirestore.instance
            .collection('stories')
            .where(FieldPath.documentId, whereIn: batch)
            .get();
    stories.addAll(
      snap.docs.map((doc) => Story.fromFirestore(doc.data(), doc.id)),
    );
  }
  return stories;
}

class BookshelfPage extends StatefulWidget {
  BookshelfPage({Key? key}) : super(key: key);

  @override
  State<BookshelfPage> createState() => _BookshelfPageState();
}

class _BookshelfPageState extends State<BookshelfPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.index = 1;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        title: const Text(
          'Sách của tôi',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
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
                Tab(text: "Đã đọc"),
                Tab(text: "Yêu thích"),
                Tab(text: "Đã lưu"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEmptyTab("Chưa có sách đã đọc!"),
                _buildStoriesTabStream(
                  uid,
                  'favoriteStories',
                  "Không có truyện yêu thích",
                ),
                _buildStoriesTabStream(
                  uid,
                  'savedStories',
                  "Không có truyện đã lưu",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTab(String msg) {
    return Container(
      color: Colors.grey[900],
      child: Center(
        child: Text(
          msg,
          style: const TextStyle(color: Colors.white54, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildStoriesTabStream(String? uid, String field, String emptyMsg) {
    if (uid == null) return _buildEmptyTab("Chưa đăng nhập");
    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnapshot) {
        if (!userSnapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final userData =
            userSnapshot.data!.data() as Map<String, dynamic>? ?? {};
        final ids = List<String>.from(userData[field] ?? []);
        if (ids.isEmpty) return _buildEmptyTab(emptyMsg);
        return FutureBuilder<List<Story>>(
          future: fetchStoriesByIds(ids),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            final books = snapshot.data ?? [];
            if (books.isEmpty) return _buildEmptyTab(emptyMsg);

            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
              ),
              itemCount: books.length,
              itemBuilder: (context, i) {
                final book = books[i];
                final isNetwork = book.coverUrl.startsWith('http');
                return GestureDetector(
                  onTap: () async {
                    final doc =
                        await FirebaseFirestore.instance
                            .collection('stories')
                            .doc(book.id)
                            .get();
                    if (!doc.exists) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Không tìm thấy truyện này'),
                        ),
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
                        categoryTitle =
                            catDoc.data()?['title'] ??
                            catDoc.data()?['name'] ??
                            'Đang cập nhật';
                      }
                    }
                    data['categoryTitle'] = categoryTitle;

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MangaDetailPage(mangaData: data),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child:
                            book.coverUrl.isNotEmpty
                                ? (isNetwork
                                    ? Image.network(
                                      book.coverUrl,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: 190,
                                    )
                                    : Image.asset(
                                      book.coverUrl.replaceFirst(
                                        RegExp(r'^/'),
                                        '',
                                      ),
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: 190,
                                    ))
                                : Container(
                                  width: double.infinity,
                                  height: 190,
                                  color: Colors.grey[800],
                                ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              book.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            book.chapter,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
