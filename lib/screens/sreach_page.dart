import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'book_detail_page.dart';

class SearchBooksPage extends StatefulWidget {
  const SearchBooksPage({Key? key}) : super(key: key);

  @override
  State<SearchBooksPage> createState() => _SearchBooksPageState();
}

class _SearchBooksPageState extends State<SearchBooksPage> {
  TextEditingController searchController = TextEditingController();
  String keyword = "";

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: const Text(
          "Tìm kiếm truyện",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm realtime
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                setState(() {
                  keyword = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: 12,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.grey,
                  size: 22,
                ),
                hintText: 'Nhập tên truyện...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[850],
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[700]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.yellow[700]!),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('stories')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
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

                final docs = snapshot.data?.docs ?? [];

                final List<Map<String, dynamic>> stories =
                    docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      String latestChapter = '';
                      if (data['chapters'] != null &&
                          (data['chapters'] as List).isNotEmpty) {
                        final chapters = data['chapters'] as List;
                        final lastChapter = chapters.last;
                        final chapterTitle = lastChapter['chapterTitle'] ?? '';
                        final chapterNumber =
                            RegExp(r'\d+').firstMatch(chapterTitle)?.group(0) ??
                            '';
                        latestChapter =
                            chapterNumber.isNotEmpty
                                ? 'Ch. $chapterNumber'
                                : chapterTitle;
                      }
                      return {
                        'id': doc.id,
                        'cover': data['coverUrl'] ?? 'assets/img/0.png',
                        'title': data['title'] ?? '',
                        'info': latestChapter,
                        'fullData': data,
                      };
                    }).toList();

                final List<Map<String, dynamic>> results =
                    keyword.isEmpty
                        ? stories
                        : stories
                            .where(
                              (s) => s['title']
                                  .toString()
                                  .toLowerCase()
                                  .contains(keyword),
                            )
                            .toList();

                if (results.isEmpty) {
                  return const Center(
                    child: Text(
                      'Không tìm thấy truyện nào',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.60,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, i) {
                    final book = results[i];
                    final isNetwork = book['cover'].toString().startsWith(
                      'http',
                    );
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => MangaDetailPage(
                                  mangaData: {
                                    ...book['fullData'],
                                    'id': book['id'],
                                    'categoryTitle': '',
                                  },
                                ),
                          ),
                        );
                      },

                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final imageHeight = (constraints.maxHeight - 36)
                              .clamp(0.0, 150.0);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: imageHeight,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child:
                                      isNetwork
                                          ? Image.network(
                                            book['cover'],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          )
                                          : Image.asset(
                                            book['cover'],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                          ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      book['title'] ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    book['info'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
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
