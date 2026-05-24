import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ChapterReadPage extends StatefulWidget {
  final List<Map<String, dynamic>> chapters;
  final int initialChapterIndex;
  const ChapterReadPage({
    Key? key,
    required this.chapters,
    this.initialChapterIndex = 0,
  }) : super(key: key);

  @override
  State<ChapterReadPage> createState() => _ChapterReadPageState();
}

class _ChapterReadPageState extends State<ChapterReadPage> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialChapterIndex;
  }

  @override
  Widget build(BuildContext context) {
    final chapter = widget.chapters[currentIndex];
    final String type = chapter['type'] ?? 'image';
    final images = chapter['images'] as List<dynamic>? ?? [];
    final String? pdf = chapter['pdf'];

    bool hasImages = type == 'image' && images.isNotEmpty;
    bool hasPdf = type == 'pdf' && pdf != null && pdf.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        title: Text(
          chapter['chapterTitle'] ?? 'Chương ${currentIndex + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child:
                hasImages
                    ? _buildImages(chapter)
                    : (hasPdf
                        ? _buildPdf(pdf)
                        : const Center(
                          child: Text(
                            "Chương này đang cập nhật",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                        )),
          ),
          _buildChapterNavigation(context),
        ],
      ),
    );
  }

  Widget _buildImages(Map<String, dynamic> chapter) {
    final images = chapter['images'] as List<dynamic>? ?? [];
    if (images.isEmpty) {
      return const Center(
        child: Text("Chưa có ảnh", style: TextStyle(color: Colors.white70)),
      );
    }
    return ListView.builder(
      itemCount: images.length,
      itemBuilder: (context, i) {
        final url = images[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Image.network(
            url,
            width: double.infinity,
            fit: BoxFit.fitWidth,
            loadingBuilder:
                (ctx, child, progress) =>
                    progress == null
                        ? child
                        : Container(
                          height: 220,
                          child: Center(
                            child: CircularProgressIndicator(
                              value:
                                  progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                          (progress.expectedTotalBytes ?? 1)
                                      : null,
                            ),
                          ),
                        ),
            errorBuilder:
                (_, __, ___) => Container(
                  color: Colors.grey[800],
                  height: 220,
                  child: const Center(
                    child: Icon(Icons.broken_image, color: Colors.white38),
                  ),
                ),
          ),
        );
      },
    );
  }

  Widget _buildPdf(String pdfUrl) {
    return SfPdfViewer.network(
      pdfUrl,
      canShowScrollHead: true,
      canShowScrollStatus: true,
    );
  }

  Widget _buildChapterNavigation(BuildContext context) {
    return Container(
      color: Colors.grey[900],
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    currentIndex == 0 ? Colors.grey : Colors.yellow[800],
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed:
                  currentIndex == 0
                      ? null
                      : () {
                        setState(() {
                          currentIndex--;
                        });
                      },
              icon: const Icon(Icons.arrow_back_ios),
              label: const Text('Chương trước'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    currentIndex == widget.chapters.length - 1
                        ? Colors.grey
                        : Colors.yellow[800],
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed:
                  currentIndex == widget.chapters.length - 1
                      ? null
                      : () {
                        setState(() {
                          currentIndex++;
                        });
                      },
              icon: const Icon(Icons.arrow_forward_ios),
              label: const Text('Chương sau'),
            ),
          ),
        ],
      ),
    );
  }
}
