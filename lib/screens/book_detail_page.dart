import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chapter_read_page.dart';

class MangaDetailPage extends StatefulWidget {
  final Map<String, dynamic> mangaData;
  const MangaDetailPage({super.key, required this.mangaData});

  @override
  State<MangaDetailPage> createState() => _MangaDetailPageState();
}

class _MangaDetailPageState extends State<MangaDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isFav = false;
  bool isSaved = false;
  bool loadingState = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchUserStatus();
  }

  void _fetchUserStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final userDoc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
    final favorite = List<String>.from(
      userDoc.data()?['favoriteStories'] ?? [],
    );
    final saved = List<String>.from(userDoc.data()?['savedStories'] ?? []);
    setState(() {
      isFav = favorite.contains(widget.mangaData['id']);
      isSaved = saved.contains(widget.mangaData['id']);
    });
  }

  Future<void> _toggleFavorite() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // Bạn có thể show dialog login ở đây nếu muốn
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng đăng nhập')));
      return;
    }
    setState(() {
      loadingState = true;
    });
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    if (isFav) {
      await ref.update({
        'favoriteStories': FieldValue.arrayRemove([widget.mangaData['id']]),
      });
    } else {
      await ref.update({
        'favoriteStories': FieldValue.arrayUnion([widget.mangaData['id']]),
      });
    }
    setState(() {
      isFav = !isFav;
      loadingState = false;
    });
  }

  Future<void> _toggleSaved() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng đăng nhập')));
      return;
    }
    setState(() {
      loadingState = true;
    });
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    if (isSaved) {
      await ref.update({
        'savedStories': FieldValue.arrayRemove([widget.mangaData['id']]),
      });
    } else {
      await ref.update({
        'savedStories': FieldValue.arrayUnion([widget.mangaData['id']]),
      });
    }
    setState(() {
      isSaved = !isSaved;
      loadingState = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final manga = widget.mangaData;
    final String coverUrl = manga['coverUrl'] ?? '';
    //final String title = manga['title'] ?? 'Tên truyện';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              coverUrl,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => Container(color: Colors.black12),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.54,
            minChildSize: 0.54,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xff222222),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      labelColor: Colors.yellow[700],
                      unselectedLabelColor: Colors.white,
                      indicatorColor: Colors.yellow[700],
                      tabs: const [
                        Tab(text: "Các chương"),
                        Tab(text: "Chi tiết"),
                        Tab(text: "Bình luận"),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _chaptersTab(scrollController, manga),
                          _detailTab(scrollController, manga),
                          _commentsTab(scrollController),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (loadingState)
            const Center(
              child: CircularProgressIndicator(color: Colors.yellow),
            ),
          Positioned(
            top: 0,
            left: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 12, top: 10),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  radius: 24,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(right: 16, top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _iconRound(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      Colors.pinkAccent,
                      _toggleFavorite,
                    ),
                    const SizedBox(height: 10),
                    _iconRound(
                      isSaved ? Icons.bookmark : Icons.bookmark_add,
                      Colors.yellow,
                      _toggleSaved,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconRound(IconData icon, Color color, VoidCallback onTap) {
    return CircleAvatar(
      backgroundColor: Colors.white70,
      radius: 22,
      child: IconButton(
        icon: Icon(icon, color: color, size: 22),
        onPressed: onTap,
      ),
    );
  }

  Widget _chaptersTab(ScrollController controller, Map<String, dynamic> manga) {
    final chapters = manga['chapters'] as List<dynamic>? ?? [];
    final coverUrl = manga['coverUrl'] ?? '';

    if (chapters.isEmpty) {
      return const Center(
        child: Text(
          'Chưa có chương nào',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
    return ListView.builder(
      controller: controller,
      itemCount: chapters.length,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      itemBuilder: (context, i) {
        final c = chapters[i];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          leading: Image.network(
            c['thumb'] ?? coverUrl,
            width: 48,
            height: 65,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder:
                (_, __, ___) =>
                    Container(color: Colors.grey[800], width: 48, height: 65),
          ),
          title: Text(
            c['chapterTitle']?.toString() ?? '',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Text(
            c['desc']?.toString() ?? '',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          trailing:
              (c['isFree'] ?? true)
                  ? const Icon(
                    Icons.play_circle_fill,
                    color: Colors.blue,
                    size: 28,
                  )
                  : Icon(
                    Icons.lock_rounded,
                    color: Colors.yellow[700],
                    size: 26,
                  ),
          onTap: () {
            final images = c['images'] as List<dynamic>?;
            final pdf = c['pdf'];
            final type = c['type'];
            if ((type == 'image' && images != null && images.isNotEmpty) ||
                (type == 'pdf' && pdf != null && pdf.toString().isNotEmpty)) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => ChapterReadPage(
                        chapters:
                            chapters
                                .map((e) => Map<String, dynamic>.from(e))
                                .toList(),
                        initialChapterIndex: i,
                      ),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Colors.black87,
                  content: Text(
                    "Chương này đang cập nhật, hãy quay lại sau!",
                    style: TextStyle(color: Colors.yellow),
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _detailTab(ScrollController controller, Map<String, dynamic> manga) {
    final String title = manga['title'] ?? '';
    final String author = manga['author'] ?? 'Đang cập nhật';
    final String description = manga['description'] ?? 'Chưa có mô tả';
    final String genre = manga['categoryTitle'] ?? 'Đang cập nhật';
    final int likes = manga['likes'] ?? 0;
    final int saves = manga['saves'] ?? 0;
    final int views = manga['views'] ?? 0;

    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.favorite, color: Colors.pinkAccent, size: 18),
              Text(" $likes", style: TextStyle(color: Colors.white)),
              SizedBox(width: 12),
              Icon(Icons.bookmark, color: Colors.yellow, size: 18),
              Text(" $saves", style: TextStyle(color: Colors.white)),
              SizedBox(width: 12),
              Icon(Icons.remove_red_eye, color: Colors.blue, size: 18),
              Text(" $views", style: TextStyle(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(genre, style: const TextStyle(color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.blueGrey,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  author,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _commentsTab(ScrollController controller) {
    final storyId = widget.mangaData['id'];
    //final currentUser = FirebaseAuth.instance.currentUser;
    final TextEditingController commentCtrl = TextEditingController();

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('comments')
                    .where('storyId', isEqualTo: storyId)
                    .orderBy(
                      'localCreatedAt',
                      descending: true,
                    ) // orderBy trường phụ
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'Chưa có bình luận',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }
              final docs = snapshot.data!.docs;
              return ListView.builder(
                controller: controller,
                padding: const EdgeInsets.all(14),
                itemCount: docs.length,
                itemBuilder: (context, i) {
                  final cmt = docs[i].data() as Map<String, dynamic>;
                  DateTime? time;
                  if (cmt['createdAt'] != null) {
                    time = (cmt['createdAt'] as Timestamp).toDate();
                  } else if (cmt['localCreatedAt'] != null) {
                    time = DateTime.fromMillisecondsSinceEpoch(
                      cmt['localCreatedAt'],
                    );
                  }
                  return ListTile(
                    leading: const Icon(Icons.person, color: Colors.yellow),
                    title: Text(
                      cmt['userName'] ?? 'Ẩn danh',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Text(
                      cmt['content'] ?? '',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: Text(
                      time != null ? _formatTime(time) : '',
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          color: Colors.grey[900],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: commentCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Viết bình luận...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    fillColor: Colors.white10,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 0,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.send,
                  color: Colors.blueAccent,
                  size: 28,
                ),
                onPressed: () async {
                  final text = commentCtrl.text.trim();
                  if (text.isEmpty) return;
                  await _addComment(text);
                  commentCtrl.clear();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Hàm thêm bình luận
  Future<void> _addComment(String text) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final now = DateTime.now();

    await FirebaseFirestore.instance.collection('comments').add({
      'storyId': widget.mangaData['id'],
      'userId': user.uid,
      'userName': user.displayName ?? 'Ẩn danh',
      'content': text,
      'createdAt': Timestamp.fromDate(now), // Không dùng serverTimestamp nữa
      'localCreatedAt': now.millisecondsSinceEpoch,
    });

    // Cập nhật lại UI sau khi gửi
    setState(() {});
  }

  // Hàm format thời gian
  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return '${time.day}/${time.month}/${time.year}';
  }
}
