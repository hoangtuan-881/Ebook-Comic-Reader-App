import 'package:flutter/material.dart';

class OnboardingPage1 extends StatelessWidget {
  final VoidCallback onFinish;
  const OnboardingPage1({super.key, required this.onFinish});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: OnboardingPagePresenter(
        pages: [
          OnboardingPageModel(
            title: 'Ứng dụng đọc truyện',
            description:
                'Xây dựng ứng dụng di động đọc truyện, tiểu thuyết, sách',
            assetImage: 'assets/img/images.png',
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8EAF6),
                Color(0xFFFFFDE7),
                Color(0xFFD1C4E9),
                Color(0xFFBBDEFB),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            textColor: Colors.black,
          ),
          OnboardingPageModel(
            title: 'Giảng viên hướng dẫn',
            description: 'Đỗ Gia Bảo',
            assetImage:
                'assets/img/gratis-png-noragami-anime-manga-yato-no-kami-youtube-anime-thumbnail.png',
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8EAF6),
                Color(0xFFFFFDE7),
                Color(0xFFD1C4E9),
                Color(0xFFBBDEFB),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            textColor: Colors.black,
          ),
          OnboardingPageModel(
            title: 'Sinh viên 1',
            description: 'Hoàng Minh Tuấn - 2001224525',
            assetImage:
                'assets/img/png-clipart-shoyo-hinata-tobio-kageyama-haikyu-anime-anime-mammal-manga.png',
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8EAF6),
                Color(0xFFFFFDE7),
                Color(0xFFD1C4E9),
                Color(0xFFBBDEFB),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            textColor: Colors.black,
          ),
          OnboardingPageModel(
            title: 'Sinh viên 2',
            description: 'Nguyễn Thị Thanh Hải - 2001221140',
            assetImage:
                'assets/img/gratis-png-manga-anime-es-el-orden-de-un-conejo-ojo-manga-thumbnail.png',
            gradient: const LinearGradient(
              colors: [
                Color(0xFFE8EAF6),
                Color(0xFFFFFDE7),
                Color(0xFFD1C4E9),
                Color(0xFFBBDEFB),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            textColor: Colors.black,
          ),
        ],
        onFinish: onFinish,
        onSkip: onFinish,
      ),
    );
  }
}

class OnboardingPagePresenter extends StatefulWidget {
  final List<OnboardingPageModel> pages;
  final VoidCallback? onSkip;
  final VoidCallback? onFinish;

  const OnboardingPagePresenter({
    super.key,
    required this.pages,
    this.onSkip,
    this.onFinish,
  });

  @override
  State<OnboardingPagePresenter> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPagePresenter> {
  int _currentPage = 0;
  final PageController _pageController = PageController(initialPage: 0);

  @override
  Widget build(BuildContext context) {
    final item = widget.pages[_currentPage];
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: item.gradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.pages.length,
                  onPageChanged: (idx) {
                    setState(() => _currentPage = idx);
                  },
                  itemBuilder: (context, idx) {
                    final item = widget.pages[idx];
                    return Column(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child:
                                item.assetImage != null
                                    ? Image.asset(
                                      item.assetImage!,
                                      fit: BoxFit.contain,
                                    )
                                    : const SizedBox(),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  item.title,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: item.textColor,
                                  ),
                                ),
                              ),
                              Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 280,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24.0,
                                  vertical: 8.0,
                                ),
                                child: Text(
                                  item.description,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: item.textColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: _currentPage == i ? 30 : 8,
                    height: 8,
                    margin: const EdgeInsets.all(2.0),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        widget.onSkip?.call();
                      },
                      child: const Text("Skip"),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        if (_currentPage == widget.pages.length - 1) {
                          widget.onFinish?.call();
                        } else {
                          _pageController.animateToPage(
                            _currentPage + 1,
                            curve: Curves.easeInOutCubic,
                            duration: const Duration(milliseconds: 250),
                          );
                        }
                      },
                      child: Row(
                        children: [
                          Text(
                            _currentPage == widget.pages.length - 1
                                ? "Finish"
                                : "Next",
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentPage == widget.pages.length - 1
                                ? Icons.done
                                : Icons.arrow_forward,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingPageModel {
  final String title;
  final String description;
  final String? assetImage;
  final Gradient? gradient;
  final Color textColor;

  OnboardingPageModel({
    required this.title,
    required this.description,
    this.assetImage,
    this.gradient,
    this.textColor = Colors.black,
  });
}
