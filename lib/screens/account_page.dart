import 'package:flutter/material.dart';
import 'contact_info_page.dart';
import 'app_info_page.dart';
import 'terms_page.dart';
import 'privacy_policy_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'account_detail_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'manage_users_page.dart';
import 'manage_stories_page.dart';
import 'package:google_sign_in/google_sign_in.dart';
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
      chapter =
          chapterNumber.isNotEmpty ? 'Chương $chapterNumber' : chapterTitle;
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

Future<List<Story>> fetchUserStories(String? uid, String field) async {
  if (uid == null) return [];
  final userDoc =
      await FirebaseFirestore.instance.collection('users').doc(uid).get();
  if (!userDoc.exists) return [];
  final userData = userDoc.data();
  if (userData == null) return [];
  final ids = List<String>.from(userData[field] ?? []);
  return fetchStoriesByIds(ids);
}

void _showSavedStories(BuildContext context) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.grey[900],
    isScrollControlled: true,
    builder: (_) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(12),
        child: FutureBuilder<List<Story>>(
          future: fetchUserStories(uid, 'savedStories'),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            final stories = snapshot.data ?? [];
            if (stories.isEmpty) {
              return const Center(
                child: Text(
                  "Bạn chưa lưu truyện nào!",
                  style: TextStyle(color: Colors.white54, fontSize: 16),
                ),
              );
            }
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.52,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: stories.length,
              itemBuilder: (context, i) {
                final book = stories[i];
                final isNetwork = book.coverUrl.startsWith('http');
                return GestureDetector(
                  onTap: () async {
                    // Fetch lại toàn bộ doc Firestore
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

                    // Lấy tên thể loại nếu muốn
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

                    // Mở MangaDetailPage với đầy đủ map
                    Navigator.push(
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
                                      height: 130,
                                    )
                                    : Image.asset(
                                      book.coverUrl.replaceFirst(
                                        RegExp(r'^/'),
                                        '',
                                      ),
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: 130,
                                    ))
                                : Container(
                                  width: double.infinity,
                                  height: 130,
                                  color: Colors.grey[800],
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        book.chapter,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
    },
  );
}

class AccountPage extends StatefulWidget {
  AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  User? _firebaseUser;

  String? _role;

  @override
  void initState() {
    super.initState();
    _firebaseUser = FirebaseAuth.instance.currentUser;
    if (_firebaseUser != null) _fetchRole();
  }

  Future<void> _fetchRole() async {
    final uid = _firebaseUser?.uid;
    if (uid == null) return;
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    setState(() {
      _role = doc.data()?['role'] ?? 'user';
    });
  }

  Widget build(BuildContext context) {
    final user = _firebaseUser;
    final bool isLoggedIn = user != null;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        title: const Text(
          'Tài khoản',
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
          const SizedBox(height: 24),
          // Avatar + tên + email
          CircleAvatar(
            radius: 44,
            backgroundImage:
                isLoggedIn
                    ? (user.photoURL != null
                        ? NetworkImage(user.photoURL!)
                        : AssetImage('assets/img/default-avatar.jpg')
                            as ImageProvider)
                    : AssetImage('assets/img/default-avatar.jpg'),
          ),
          const SizedBox(height: 16),
          Text(
            isLoggedIn ? (user.displayName ?? 'Không tên') : 'Khách',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            isLoggedIn ? (user.email ?? '') : '',
            style: const TextStyle(color: Colors.grey, fontSize: 15),
          ),
          const SizedBox(height: 28),
          // Các phần lựa chọn
          Expanded(
            child: ListView(
              children: [
                if (isLoggedIn) ...[
                  // ===== CÁ NHÂN =====
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 0, 6),
                    child: Text(
                      "CÁ NHÂN",
                      style: TextStyle(
                        color: Colors.yellow[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.yellow),
                    title: const Text(
                      'Chi tiết tài khoản',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AccountDetailPage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.star, color: Colors.yellow),
                    title: const Text(
                      'Nâng cấp tài khoản',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.bookmark, color: Colors.yellow),
                    title: const Text(
                      'Truyện đã lưu',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => _showSavedStories(context),
                  ),
                ],
                ListTile(
                  leading: Icon(
                    isLoggedIn ? Icons.logout : Icons.login,
                    color: isLoggedIn ? Colors.redAccent : Colors.green,
                  ),
                  title: Text(
                    isLoggedIn ? 'Đăng xuất' : 'Đăng nhập',
                    style: TextStyle(
                      color: isLoggedIn ? Colors.redAccent : Colors.green,
                    ),
                  ),
                  onTap: () async {
                    if (isLoggedIn) {
                      await FirebaseAuth.instance.signOut();
                      final googleSignIn = GoogleSignIn();
                      await googleSignIn.signOut();

                      setState(() {
                        _firebaseUser = null;
                      });

                      Navigator.of(context).pushReplacementNamed('login');
                    } else {
                      Navigator.of(context).pushReplacementNamed('login');
                    }
                  },
                ),
                // ===== QUẢN LÝ =====
                if (isLoggedIn && _role == 'admin') ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 0, 6),
                    child: Text(
                      "QUẢN LÝ",
                      style: TextStyle(
                        color: Colors.yellow[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.manage_accounts,
                      color: Colors.yellow,
                    ),
                    title: const Text(
                      'Quản lý tài khoản',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ManageUsersPage(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.yellow,
                    ),
                    title: const Text(
                      'Quản lý truyện - sách',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ManageStoriesPage(),
                        ),
                      );
                    },
                  ),
                ],

                // ===== ỨNG DỤNG =====
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 0, 6),
                  child: Text(
                    "ỨNG DỤNG",
                    style: TextStyle(
                      color: Colors.yellow[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.phone_in_talk,
                    color: Colors.yellow,
                  ),
                  title: const Text(
                    'Thông tin liên hệ',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const ContactInfoPage(),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.yellow),
                  title: const Text(
                    'Thông tin ứng dụng',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const AppInfoPage(),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.description, color: Colors.yellow),
                  title: const Text(
                    'Điều khoản ứng dụng',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const TermsPage(),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip, color: Colors.yellow),
                  title: const Text(
                    'Chính sách bảo mật',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => const PrivacyPolicyPage(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
