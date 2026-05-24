import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'category_books_page.dart';
import 'book_detail_page.dart'; // Nếu muốn nhảy vào truyện ngay trong danh sách (thường mở ở category)
import 'new_comics_page.dart';
import 'trending_comics_page.dart';
import 'sreach_page.dart';

class Comic {
  final String id;
  final String coverUrl;
  final String title;
  final String chapter;
  final int views;

  Comic({
    required this.id,
    required this.coverUrl,
    required this.title,
    required this.chapter,
    required this.views,
  });

  factory Comic.fromFirestore(Map<String, dynamic> data, String docId) {
    String chapter = '';
    if (data['chapters'] != null && (data['chapters'] as List).isNotEmpty) {
      final chapters = data['chapters'] as List;
      final lastChapter = chapters.last;
      final chapterTitle = lastChapter['chapterTitle'] ?? '';
      final chapterNumber =
          RegExp(r'\d+').firstMatch(chapterTitle)?.group(0) ?? '';
      chapter = chapterNumber.isNotEmpty ? 'Ch. $chapterNumber' : chapterTitle;
    }
    return Comic(
      id: docId,
      coverUrl: data['coverUrl'] ?? '',
      title: data['title'] ?? '',
      chapter: chapter,
      views: data['views'] ?? 0,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, List<Comic>>> futureSections;

  @override
  void initState() {
    super.initState();
    futureSections = fetchSections();
  }

  Future<List<Comic>> fetchComics({
    String? categoryId,
    String orderBy = 'createdAt',
    bool desc = true,
  }) async {
    Query query = FirebaseFirestore.instance.collection('stories');
    if (categoryId != null) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }
    query = query.orderBy(orderBy, descending: desc).limit(5);
    final snap = await query.get();
    return snap.docs
        .map(
          (doc) =>
              Comic.fromFirestore(doc.data() as Map<String, dynamic>, doc.id),
        )
        .toList();
  }

  Future<Map<String, List<Comic>>> fetchSections() async {
    final newComics = await fetchComics(orderBy: 'createdAt', desc: true);
    final trendingComics = await fetchComics(orderBy: 'views', desc: true);
    final huyenhuyenComics = await fetchComics(
      categoryId: 'X9ZWyCHRe395qRLEEnNc',
      orderBy: 'createdAt',
      desc: true,
    );
    final haihuocComics = await fetchComics(
      categoryId: '3tUsAI1VtWnCZbzFJb1p',
      orderBy: 'createdAt',
      desc: true,
    );

    return {
      'new': newComics,
      'trending': trendingComics,
      'huyenhuyen': huyenhuyenComics,
      'haihuoc': haihuocComics,
    };
  }

  void _goToCategory(
    BuildContext context,
    String categoryTitle,
    String categoryId,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => CategoryBooksPage(
              categoryTitle: categoryTitle,
              categoryId: categoryId,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        title: const Text(
          'Trang chủ',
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
      body: FutureBuilder<Map<String, List<Comic>>>(
        future: futureSections,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Lỗi tải dữ liệu',
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          final data = snapshot.data ?? {};
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 220,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  children: [
                    _bannerImage('assets/img/gintama-banner.png'),
                    const SizedBox(width: 10),
                    _bannerImage('assets/img/002.jpg'),
                    const SizedBox(width: 10),
                    _bannerImage('assets/img/000.jpeg'),
                  ],
                ),
              ),
              _sectionTitle(
                Icons.fiber_new,
                "TRUYỆN MỚI",
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NewComicsPage()),
                    ),
              ),
              _comicList(data['new'] ?? [], "Truyện mới"),
              _sectionTitle(
                Icons.trending_up,
                "XU HƯỚNG",
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TrendingComicsPage()),
                    ),
              ),
              _comicList(data['trending'] ?? [], "Xu hướng"),
              _sectionTitle(
                Icons.auto_awesome,
                "HUYỀN HUYỄN - TU TIÊN",
                onTap:
                    () => _goToCategory(
                      context,
                      "Huyền Huyễn - Tu Tiên",
                      "X9ZWyCHRe395qRLEEnNc",
                    ),
              ),
              _comicList(data['huyenhuyen'] ?? [], "Huyền Huyễn - Tu Tiên"),
              _sectionTitle(
                Icons.book,
                "HÀI HƯỚC - ĐỜI THƯỜNG",
                onTap:
                    () => _goToCategory(
                      context,
                      "Hài Hước - Đời Thường",
                      "3tUsAI1VtWnCZbzFJb1p",
                    ),
              ),
              _comicList(data['haihuoc'] ?? [], "Hài Hước - Đời Thường"),
            ],
          );
        },
      ),
    );
  }

  Widget _bannerImage(String asset) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(asset, fit: BoxFit.cover),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      child: Row(
        children: [
          Icon(icon, color: Colors.yellow[700], size: 22),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Icon(
              Icons.arrow_forward,
              color: Colors.yellow[700],
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  Widget _comicList(List<Comic> comics, String categoryTitle) {
    return SizedBox(
      height: 230,
      child: ListView.separated(
        padding: const EdgeInsets.only(left: 14, top: 12, bottom: 4, right: 14),
        scrollDirection: Axis.horizontal,
        itemCount: comics.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final comic = comics[i];
          return GestureDetector(
            onTap: () async {
              // Show loading dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder:
                    (_) => const Center(child: CircularProgressIndicator()),
              );
              // Truy vấn chi tiết truyện từ Firestore
              final doc =
                  await FirebaseFirestore.instance
                      .collection('stories')
                      .doc(comic.id)
                      .get();
              Navigator.pop(context); // Close loading dialog

              if (!doc.exists) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Không tìm thấy truyện!')),
                );
                return;
              }

              final data = doc.data() ?? {};
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => MangaDetailPage(
                        mangaData: {
                          ...data,
                          'id': comic.id,
                          'categoryTitle':
                              categoryTitle, // <-- truyền thêm categoryTitle
                        },
                      ),
                ),
              );
            },
            child: _comicCover(comic.coverUrl, comic.title, comic.chapter),
          );
        },
      ),
    );
  }

  Widget _comicCover(String coverUrl, String title, String chapters) {
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.66,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                coverUrl,
                fit: BoxFit.cover,
                errorBuilder:
                    (c, e, s) => Container(
                      color: Colors.grey[800],
                      child: Icon(Icons.broken_image, color: Colors.white38),
                    ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                chapters,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
