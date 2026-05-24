import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_chapter_page.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:permission_handler/permission_handler.dart';

class ManageStoriesPage extends StatelessWidget {
  const ManageStoriesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Quản lý truyện',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.yellow),
            tooltip: 'Thêm truyện mới',
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CreateStoryPage()),
              );
              if (result == true) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Đã thêm truyện mới!',
                        style: TextStyle(color: Colors.greenAccent),
                      ),
                      backgroundColor: Colors.black87,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('stories')
                .orderBy('createdAt', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return const Center(
              child: Text(
                'Lỗi tải dữ liệu',
                style: TextStyle(color: Colors.red),
              ),
            );
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty)
            return const Center(
              child: Text(
                'Chưa có truyện nào',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder:
                (_, __) => Divider(color: Colors.white12, height: 18),
            itemBuilder: (context, i) {
              final doc = docs[i];
              final data = doc.data() as Map<String, dynamic>;
              final String title = data['title'] ?? '';
              final String author = data['author'] ?? 'Đang cập nhật';
              final String coverUrl = data['coverUrl'] ?? '';
              return ListTile(
                leading:
                    (coverUrl.startsWith('http'))
                        ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(
                            coverUrl,
                            width: 45,
                            height: 65,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Container(
                                  width: 45,
                                  height: 65,
                                  color: Colors.grey[700],
                                ),
                          ),
                        )
                        : Container(
                          width: 45,
                          height: 65,
                          color: Colors.grey[700],
                        ),
                title: Text(
                  title,
                  style: TextStyle(
                    color: Colors.yellow[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  'Tác giả: $author',
                  style: TextStyle(color: Colors.white70),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) =>
                              EditStoryPage(storyId: doc.id, storyData: data),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class EditStoryPage extends StatefulWidget {
  final String storyId;
  final Map<String, dynamic> storyData;
  const EditStoryPage({
    required this.storyId,
    required this.storyData,
    Key? key,
  }) : super(key: key);

  @override
  State<EditStoryPage> createState() => _EditStoryPageState();
}

class _EditStoryPageState extends State<EditStoryPage> {
  late TextEditingController titleCtrl;
  late TextEditingController authorCtrl;
  late TextEditingController descriptionCtrl;
  late TextEditingController coverCtrl;
  late List<Map<String, dynamic>> chapters;
  List<Map<String, dynamic>> categories = [];
  String? selectedCategoryId;
  bool loadingCategories = true;

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController(text: widget.storyData['title'] ?? '');
    authorCtrl = TextEditingController(text: widget.storyData['author'] ?? '');
    descriptionCtrl = TextEditingController(
      text: widget.storyData['description'] ?? '',
    );
    coverCtrl = TextEditingController(text: widget.storyData['coverUrl'] ?? '');
    selectedCategoryId = widget.storyData['categoryId'] ?? null;
    chapters =
        (widget.storyData['chapters'] as List?)
            ?.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList() ??
        [];
    _fetchCategories();
  }

  Future<void> _pickCoverImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final file = File(picked.path);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đang tải ảnh lên...')));

    try {
      final fileName =
          'covers/${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
      final ref = FirebaseStorage.instance.ref().child(fileName);
      await ref.putFile(file);
      final url = await ref.getDownloadURL();
      if (!mounted) return;
      setState(() {
        coverCtrl.text = url;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đã cập nhật ảnh bìa!')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi tải ảnh: $e')));
    }
  }

  Future<void> _fetchCategories() async {
    setState(() => loadingCategories = true);
    final snap =
        await FirebaseFirestore.instance.collection('categories').get();
    setState(() {
      categories =
          snap.docs.map((doc) {
            final d = doc.data();
            return {
              'id': doc.id,
              'name': d['name'] ?? '',
              'coverUrl': d['coverUrl'] ?? '',
              'description': d['description'] ?? '',
            };
          }).toList();
      loadingCategories = false;
    });
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    authorCtrl.dispose();
    descriptionCtrl.dispose();
    coverCtrl.dispose();
    super.dispose();
  }

  void _save() async {
    final ref = FirebaseFirestore.instance
        .collection('stories')
        .doc(widget.storyId);

    final oldCategoryId = widget.storyData['categoryId'];

    await ref.update({
      'title': titleCtrl.text.trim(),
      'author': authorCtrl.text.trim(),
      'description': descriptionCtrl.text.trim(),
      'coverUrl': coverCtrl.text.trim(),
      'categoryId': selectedCategoryId ?? '',
      'chapters': chapters,
    });

    // Nếu đổi danh mục thì cập nhật lại cả cũ và mới
    if (oldCategoryId != null && oldCategoryId != selectedCategoryId) {
      await updateCategoryStoryCount(oldCategoryId);
    }
    if (selectedCategoryId != null) {
      await updateCategoryStoryCount(selectedCategoryId!);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã cập nhật truyện!')));
    Navigator.pop(context);
  }

  void _editChapter(int i) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder:
            (_) => EditChapterPage(
              chapter: chapters[i],
              chapterIndex: i,
              totalChapters: chapters.length,
            ),
      ),
    );
    if (result != null) setState(() => chapters[i] = result);
  }

  void _addChapter() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditChapterPage(totalChapters: chapters.length),
      ),
    );
    if (result != null) setState(() => chapters.add(result));
  }

  void _deleteChapter(int i) {
    setState(() => chapters.removeAt(i));
  }

  void _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: Colors.grey[900],
            title: const Text(
              'Xác nhận xóa truyện',
              style: TextStyle(color: Colors.redAccent),
            ),
            content: const Text(
              'Bạn có chắc chắn muốn xóa truyện này? Thao tác này không thể hoàn tác!',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton(
                child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: const Text(
                  'Xóa',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
    );

    if (confirm == true) {
      // Lấy lại categoryId của truyện trước khi xóa
      final catId = widget.storyData['categoryId'];

      await FirebaseFirestore.instance
          .collection('stories')
          .doc(widget.storyId)
          .delete();

      // Cập nhật lại số lượng truyện cho danh mục đó
      if (catId != null && catId.toString().isNotEmpty) {
        await updateCategoryStoryCount(catId);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã xóa truyện!',
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
      );
      Navigator.pop(context); // Quay lại trang quản lý truyện
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Sửa truyện', style: TextStyle(color: Colors.yellow[700])),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.yellow),
            onPressed: _save,
            tooltip: "Lưu",
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent),
            tooltip: "Xóa truyện",
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _label('Tên truyện'),
          TextField(
            controller: titleCtrl,
            style: _inputStyle,
            decoration: _inputDecoration('Tên truyện'),
          ),
          _label('Tác giả'),
          TextField(
            controller: authorCtrl,
            style: _inputStyle,
            decoration: _inputDecoration('Tác giả'),
          ),
          _label('Mô tả'),
          TextField(
            controller: descriptionCtrl,
            style: _inputStyle,
            decoration: _inputDecoration('Mô tả'),
            maxLines: 2,
          ),
          _label('Danh mục'),
          loadingCategories
              ? const Text(
                'Đang tải danh mục...',
                style: TextStyle(color: Colors.white60),
              )
              : DropdownButtonFormField<String>(
                value: selectedCategoryId,
                dropdownColor: Colors.grey[900],
                items:
                    categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat['id'],
                        child: Text(
                          cat['name'],
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                onChanged: (val) => setState(() => selectedCategoryId = val),
                decoration: _inputDecoration('Chọn danh mục'),
              ),
          _label('Ảnh bìa'),
          Row(
            children: [
              GestureDetector(
                onTap: _pickCoverImage,
                child:
                    coverCtrl.text.isNotEmpty
                        ? Image.network(
                          coverCtrl.text,
                          width: 64,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Container(
                                width: 64,
                                height: 90,
                                color: Colors.grey[700],
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.white54,
                                ),
                              ),
                        )
                        : Container(
                          width: 64,
                          height: 90,
                          color: Colors.grey[800],
                          child: const Icon(
                            Icons.add_a_photo,
                            color: Colors.yellow,
                          ),
                        ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  coverCtrl.text.isNotEmpty
                      ? 'Đã chọn: ${coverCtrl.text.substring(0, 30)}...'
                      : 'Bấm vào hình để chọn ảnh',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          _label('Danh sách chương (${chapters.length})'),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: chapters.length,
            itemBuilder: (context, i) {
              final chap = chapters[i];
              return Card(
                color: Colors.grey[850],
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(
                    chap['chapterTitle'] ?? '',
                    style: TextStyle(color: Colors.yellow[600]),
                  ),
                  subtitle: Text(
                    'ID: ${chap['chapterId']}  |  Ảnh: ${(chap['images'] as List?)?.length ?? 0}',
                    style: TextStyle(color: Colors.white54),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blueAccent,
                          size: 20,
                        ),
                        onPressed: () => _editChapter(i),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        onPressed: () => _deleteChapter(i),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _addChapter,
            icon: const Icon(Icons.add),
            label: const Text('Thêm chương'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow[800],
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  TextStyle get _inputStyle =>
      const TextStyle(color: Colors.white, fontSize: 15);
  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.grey),
    filled: true,
    fillColor: Colors.grey[850],
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey),
      borderRadius: BorderRadius.circular(7),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.yellow),
      borderRadius: BorderRadius.circular(7),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
  );
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 3),
    child: Text(
      text,
      style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold),
    ),
  );
}

class CreateStoryPage extends StatefulWidget {
  const CreateStoryPage({Key? key}) : super(key: key);

  @override
  State<CreateStoryPage> createState() => _CreateStoryPageState();
}

class _CreateStoryPageState extends State<CreateStoryPage> {
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController authorCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();
  List<Map<String, dynamic>> chapters = [];
  String? coverUrl;
  String? selectedCategoryId;
  List<Map<String, dynamic>> categories = [];
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    final snap =
        await FirebaseFirestore.instance.collection('categories').get();
    setState(() {
      categories =
          snap.docs.map((doc) {
            final d = doc.data();
            return {
              'id': doc.id,
              'name': d['name'] ?? '',
              'coverUrl': d['coverUrl'] ?? '',
              'description': d['description'] ?? '',
            };
          }).toList();
    });
  }

  Future<void> _pickCover() async {
    final status = await Permission.photos.request();

    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng cấp quyền truy cập thư viện ảnh'),
        ),
      );
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (picked != null) {
      setState(() => uploading = true);
      final file = File(picked.path);
      final filename =
          'covers/${DateTime.now().millisecondsSinceEpoch}_${picked.name}';
      final ref = FirebaseStorage.instance.ref().child(filename);
      final uploadTask = await ref.putFile(file);
      final url = await uploadTask.ref.getDownloadURL();
      setState(() {
        coverUrl = url;
        uploading = false;
      });
    }
  }

  void _save() async {
    if (titleCtrl.text.trim().isEmpty ||
        coverUrl == null ||
        selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Vui lòng nhập đủ tên truyện, ảnh bìa và chọn danh mục!',
          ),
        ),
      );
      return;
    }
    final ref = FirebaseFirestore.instance.collection('stories').doc();
    await ref.set({
      'title': titleCtrl.text.trim(),
      'author': authorCtrl.text.trim(),
      'description': descriptionCtrl.text.trim(),
      'coverUrl': coverUrl,
      'categoryId': selectedCategoryId,
      'chapters': chapters,
      'createdAt': DateTime.now().toIso8601String(),
      'isFree': true,
      'likes': 0,
      'saves': 0,
      'views': 0,
    });

    if (selectedCategoryId != null) {
      await updateCategoryStoryCount(selectedCategoryId!);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã thêm truyện mới!')));
    Navigator.pop(context, true);
  }

  void _addChapter() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditChapterPage(totalChapters: chapters.length),
      ),
    );
    if (result != null) setState(() => chapters.add(result));
  }

  void _deleteChapter(int i) => setState(() => chapters.removeAt(i));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Thêm truyện',
          style: TextStyle(color: Colors.yellow),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.yellow),
            onPressed: uploading ? null : _save,
            tooltip: "Lưu",
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _label('Tên truyện'),
          TextField(
            controller: titleCtrl,
            style: _inputStyle,
            decoration: _inputDecoration('Tên truyện'),
          ),
          _label('Tác giả'),
          TextField(
            controller: authorCtrl,
            style: _inputStyle,
            decoration: _inputDecoration('Tác giả'),
          ),
          _label('Mô tả'),
          TextField(
            controller: descriptionCtrl,
            style: _inputStyle,
            decoration: _inputDecoration('Mô tả'),
            maxLines: 2,
          ),
          _label('Danh mục'),
          categories.isEmpty
              ? const Text(
                'Đang tải danh mục...',
                style: TextStyle(color: Colors.white60),
              )
              : DropdownButtonFormField<String>(
                value: selectedCategoryId,
                dropdownColor: Colors.grey[900],
                items:
                    categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat['id'],
                        child: Text(
                          cat['name'],
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                onChanged: (val) => setState(() => selectedCategoryId = val),
                decoration: _inputDecoration('Chọn danh mục'),
              ),
          _label('Ảnh bìa'),
          Row(
            children: [
              InkWell(
                onTap: uploading ? null : _pickCover,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.yellow),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[900],
                  ),
                  width: 75,
                  height: 95,
                  child:
                      uploading
                          ? const Center(child: CircularProgressIndicator())
                          : (coverUrl != null
                              ? Image.network(coverUrl!, fit: BoxFit.cover)
                              : const Center(
                                child: Icon(
                                  Icons.add_a_photo,
                                  color: Colors.yellow,
                                ),
                              )),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  coverUrl != null
                      ? 'Đã chọn ảnh bìa!'
                      : 'Nhấn để chọn ảnh bìa từ máy.',
                  style: TextStyle(
                    color:
                        coverUrl != null ? Colors.greenAccent : Colors.white54,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _label('Danh sách chương (${chapters.length})'),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: chapters.length,
            itemBuilder: (context, i) {
              final chap = chapters[i];
              return Card(
                color: Colors.grey[850],
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(
                    chap['chapterTitle'] ?? '',
                    style: TextStyle(color: Colors.yellow[600]),
                  ),
                  subtitle: Text(
                    'ID: ${chap['chapterId']}  |  Ảnh: ${(chap['images'] as List?)?.length ?? 0}',
                    style: TextStyle(color: Colors.white54),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                    onPressed: () => _deleteChapter(i),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: _addChapter,
            icon: const Icon(Icons.add),
            label: const Text('Thêm chương'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.yellow[800],
              foregroundColor: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  TextStyle get _inputStyle =>
      const TextStyle(color: Colors.white, fontSize: 15);
  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.grey),
    filled: true,
    fillColor: Colors.grey[850],
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey),
      borderRadius: BorderRadius.circular(7),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.yellow),
      borderRadius: BorderRadius.circular(7),
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
  );
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 3),
    child: Text(
      text,
      style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold),
    ),
  );
}

Future<void> updateCategoryStoryCount(String categoryId) async {
  final snap =
      await FirebaseFirestore.instance
          .collection('stories')
          .where('categoryId', isEqualTo: categoryId)
          .get();
  final count = snap.docs.length;
  await FirebaseFirestore.instance
      .collection('categories')
      .doc(categoryId)
      .update({'storyCount': count});
}
