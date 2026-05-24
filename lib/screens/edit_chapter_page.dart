import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

Future<String?> uploadToFirebase(String filePath) async {
  try {
    //String fileName = path.basename(filePath);
    String ext = path.extension(filePath);
    String uniqueName = '${DateTime.now().millisecondsSinceEpoch}$ext';

    final ref = FirebaseStorage.instance
        .ref()
        .child('chapter_images')
        .child(uniqueName);

    final uploadTask = await ref.putFile(File(filePath));
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    return downloadUrl;
  } catch (e) {
    debugPrint('Lỗi upload ảnh: $e');
    return null;
  }
}

Future<String?> uploadPdfToFirebase(String filePath) async {
  try {
    String ext = path.extension(filePath);
    String uniqueName = '${DateTime.now().millisecondsSinceEpoch}$ext';

    final ref = FirebaseStorage.instance
        .ref()
        .child('chapter_pdfs')
        .child(uniqueName);

    final uploadTask = await ref.putFile(File(filePath));
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    return downloadUrl;
  } catch (e) {
    debugPrint('Lỗi upload PDF: $e');
    return null;
  }
}

class EditChapterPage extends StatefulWidget {
  final Map<String, dynamic>? chapter;
  final int? chapterIndex;
  final int totalChapters;

  const EditChapterPage({
    Key? key,
    this.chapter,
    this.chapterIndex,
    required this.totalChapters,
  }) : super(key: key);

  @override
  State<EditChapterPage> createState() => _EditChapterPageState();
}

class _EditChapterPageState extends State<EditChapterPage> {
  late TextEditingController chapterIdCtrl;
  late TextEditingController chapterTitleCtrl;
  late TextEditingController pdfCtrl;
  List<String> images = [];
  String type = 'image';

  @override
  void initState() {
    super.initState();
    if (widget.chapter != null) {
      chapterIdCtrl = TextEditingController(
        text: widget.chapter!['chapterId'] ?? '',
      );
      chapterTitleCtrl = TextEditingController(
        text: widget.chapter!['chapterTitle'] ?? '',
      );
      pdfCtrl = TextEditingController(text: widget.chapter!['pdf'] ?? '');
      images = List<String>.from(widget.chapter!['images'] ?? []);
      type = widget.chapter!['type'] ?? (images.isNotEmpty ? 'image' : 'pdf');
    } else {
      final nextNum = widget.totalChapters + 1;
      chapterIdCtrl = TextEditingController(text: 'chuong_$nextNum');
      chapterTitleCtrl = TextEditingController(text: 'Chương $nextNum');
      pdfCtrl = TextEditingController();
      images = [];
      type = 'image';
    }
  }

  @override
  void dispose() {
    chapterIdCtrl.dispose();
    chapterTitleCtrl.dispose();
    pdfCtrl.dispose();
    super.dispose();
  }

  void _pickAndUploadPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      final pdfUrl = await uploadPdfToFirebase(result.files.single.path!);
      Navigator.pop(context);
      if (pdfUrl != null) {
        setState(() => pdfCtrl.text = pdfUrl);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Thêm PDF thành công!',
              style: TextStyle(color: Colors.greenAccent),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Upload PDF thất bại!',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        );
      }
    }
  }

  void _addImage() async {
    // Yêu cầu quyền
    final status =
        await Permission.photos
            .request(); // hoặc Permission.storage với Android cũ
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng cấp quyền truy cập thư viện ảnh'),
        ),
      );
      return;
    }

    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final imageUrl = await uploadToFirebase(picked.path);

      Navigator.pop(context);

      if (imageUrl != null) {
        setState(() => images.add(imageUrl));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Thêm ảnh thành công!',
              style: TextStyle(color: Colors.greenAccent),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Upload ảnh thất bại!',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        );
      }
    }
  }

  void _moveImage(int oldIndex, int newIndex) {
    setState(() {
      final img = images.removeAt(oldIndex);
      images.insert(newIndex, img);
    });
  }

  void _deleteImage(int i) => setState(() => images.removeAt(i));

  void _save() {
    if (chapterIdCtrl.text.trim().isEmpty ||
        chapterTitleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập đủ thông tin chương!')),
      );
      return;
    }
    if (type == 'image' && images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chương truyện ảnh cần ít nhất 1 ảnh!')),
      );
      return;
    }
    if (type == 'pdf' && pdfCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chương PDF cần có link PDF!')),
      );
      return;
    }
    final result = {
      'chapterId': chapterIdCtrl.text.trim(),
      'chapterTitle': chapterTitleCtrl.text.trim(),
      'images': images,
      'pdf': pdfCtrl.text.trim(),
      'type': type,
    };
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: Text(
          widget.chapter != null ? 'Sửa chương' : 'Thêm chương mới',
          style: TextStyle(color: Colors.yellow[700]),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.save, color: Colors.yellow),
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: chapterIdCtrl,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'ID chương',
              labelStyle: TextStyle(color: Colors.white),
            ),
          ),
          TextField(
            controller: chapterTitleCtrl,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Tên chương',
              labelStyle: TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Kiểu chương:', style: TextStyle(color: Colors.yellow)),
              const SizedBox(width: 16),
              DropdownButton<String>(
                value: type,
                dropdownColor: Colors.black,
                items: [
                  DropdownMenuItem(
                    child: Text('Ảnh', style: TextStyle(color: Colors.white)),
                    value: 'image',
                  ),
                  DropdownMenuItem(
                    child: Text('PDF', style: TextStyle(color: Colors.white)),
                    value: 'pdf',
                  ),
                ],
                onChanged: (val) => setState(() => type = val ?? 'image'),
              ),
            ],
          ),
          if (type == 'image')
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Ảnh chương:', style: TextStyle(color: Colors.yellow)),
                    IconButton(
                      icon: Icon(Icons.add_a_photo, color: Colors.yellow),
                      onPressed: _addImage,
                    ),
                  ],
                ),
                if (images.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Chưa có ảnh nào!',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                ReorderableListView(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  onReorder: _moveImage,
                  children: [
                    for (int i = 0; i < images.length; i++)
                      ListTile(
                        key: ValueKey(images[i]),
                        leading: Image.network(
                          images[i],
                          width: 54,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Container(
                                width: 54,
                                height: 72,
                                color: Colors.grey,
                              ),
                        ),
                        title: Text(
                          'Ảnh ${i + 1}',
                          style: TextStyle(color: Colors.white),
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteImage(i),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          if (type == 'pdf')
            Row(
              children: [
                Expanded(
                  child: Text(
                    pdfCtrl.text.isNotEmpty
                        ? pdfCtrl.text
                        : 'Chưa chọn file PDF',
                    style: TextStyle(color: Colors.white70),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  icon: Icon(Icons.upload_file, color: Colors.yellow),
                  label: Text(
                    'Chọn PDF',
                    style: TextStyle(color: Colors.yellow),
                  ),
                  onPressed: _pickAndUploadPdf,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
