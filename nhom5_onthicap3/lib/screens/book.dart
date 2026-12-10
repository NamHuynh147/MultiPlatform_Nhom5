import 'package:flutter/material.dart';

import 'package:pdfrx/pdfrx.dart';

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _books = [
    _Book(title: 'Sinh học', assetPath: 'assets/sgk/sinh.pdf'),
    _Book(title: 'Ngữ văn - Tập 1', assetPath: 'assets/sgk/van_tap1.pdf'),
    _Book(title: 'Ngữ văn - Tập 2', assetPath: 'assets/sgk/van_tap2.pdf'),
  ];
  static const _bookCovers = [
    _BookCover(assetPath: 'assets/sgk/sinh.pdf'),
    _BookCover(assetPath: 'assets/sgk/van_tap1.pdf'),
    _BookCover(assetPath: 'assets/sgk/van_tap2.pdf'),
  ];

  int? _selectedIndex;
  bool _isViewing = false;
  final PdfViewerController _pdfViewerController = PdfViewerController();
  final TextEditingController _pageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pdfViewerController.addListener(_onPdfChanged);
  }

  @override
  void dispose() {
    _pdfViewerController.removeListener(_onPdfChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onPdfChanged() {
    if (!mounted) return;
    setState(() {
      final pageNumber = _pdfViewerController.pageNumber;
      if (pageNumber != null) {
        _pageController.text = '$pageNumber';
        _pageController.selection = TextSelection.collapsed(
          offset: _pageController.text.length,
        );
      }
    });
  }

  void _onSelectBook(int index) {
    setState(() {
      _selectedIndex = index;
      _isViewing = false;
      _pageController.clear();
    });
  }

  void _onView() {
    if (_selectedIndex == null) return;
    setState(() => _isViewing = true);
  }

  void _onReturnToBookSelection() {
    setState(() => _isViewing = false);
    _scaffoldKey.currentState?.closeEndDrawer();
  }

  Future<void> _onPrevious() async {
    if (!_pdfViewerController.isReady) return;
    final current = _pdfViewerController.pageNumber ?? 1;
    if (current <= 1) return;
    await _pdfViewerController.goToPage(pageNumber: current - 1);
  }

  Future<void> _onNext() async {
    if (!_pdfViewerController.isReady) return;
    final current = _pdfViewerController.pageNumber ?? 1;
    if (current >= _pdfViewerController.pageCount) return;
    await _pdfViewerController.goToPage(pageNumber: current + 1);
  }

  Future<void> _onZoomIn() {
    return _pdfViewerController.zoomUp();
  }

  Future<void> _onZoomOut() {
    return _pdfViewerController.zoomDown();
  }

  Future<void> _onFitWidth() async {
    if (!_pdfViewerController.isReady) return;
    final current = _pdfViewerController.pageNumber ?? 1;
    final matrix = _pdfViewerController.calcMatrixFitWidthForPage(
      pageNumber: current,
    );
    if (matrix != null) {
      await _pdfViewerController.goTo(matrix);
    }
  }

  Future<void> _onGoToPage() async {
    if (!_pdfViewerController.isReady) return;
    final pageNumber = int.tryParse(_pageController.text.trim());
    if (pageNumber == null) return;
    final target = pageNumber.clamp(1, _pdfViewerController.pageCount);
    await _pdfViewerController.goToPage(pageNumber: target);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _selectedIndex;
    final selectedBook = selectedIndex == null ? null : _books[selectedIndex];

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(title: const Text('Sách giáo khoa')),
      body: _isViewing && selectedBook != null
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _onZoomIn,
                        icon: const Icon(Icons.zoom_in),
                        label: const Text('Phóng to'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onZoomOut,
                        icon: const Icon(Icons.zoom_out),
                        label: const Text('Thu nhỏ'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onFitWidth,
                        icon: const Icon(Icons.fit_screen),
                        label: const Text('Vừa chiều rộng'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _onPrevious,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Trước'),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 72,
                        child: TextField(
                          controller: _pageController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          onSubmitted: (_) => _onGoToPage(),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _onNext,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Sau'),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _pdfViewerController.isReady
                            ? '/ ${_pdfViewerController.pageCount}'
                            : '',
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: PdfViewer.asset(
                    selectedBook.assetPath,
                    controller: _pdfViewerController,
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Chọn sách giáo khoa',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                RadioGroup<int>(
                  groupValue: _selectedIndex,
                  onChanged: (value) {
                    if (value != null) _onSelectBook(value);
                  },
                  child: Column(
                    children: [
                      for (var i = 0; i < _books.length; i++)
                        Card(
                          child: InkWell(
                            onTap: () => _onSelectBook(i),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 112,
                                    height: 158,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: _bookCovers[i],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      _books[i].title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  Radio<int>(value: i),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _selectedIndex == null ? null : _onView,
                  icon: const Icon(Icons.menu_book),
                  label: const Text('Xem sách'),
                ),
              ],
            ),
      endDrawer: Drawer(
        child: Column(
          children: [
            if (_isViewing && selectedBook != null) ...[
              ElevatedButton.icon(
                onPressed: _onReturnToBookSelection,
                label: const Text('Chọn sách khác'),
                icon: const Icon(Icons.arrow_back),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: _selectedIndex == null ? null : _onView,
                icon: const Icon(Icons.menu_book),
                label: const Text('Xem sách đang chọn'),
              ),
            ],

            if (_isViewing && selectedBook != null)
              Expanded(
                child: PdfDocumentViewBuilder.asset(
                  selectedBook.assetPath,
                  builder: (ctx, doc) => ListView.builder(
                    itemCount: doc?.pages.length ?? 0,
                    itemBuilder: (ctx, idx) {
                      final pageNumber = idx + 1;
                      final isCurrentPage =
                          _pdfViewerController.pageNumber == pageNumber;

                      return Card(
                        child: InkWell(
                          onTap: () async {
                            await _pdfViewerController.goToPage(
                              pageNumber: pageNumber,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          },
                          child: Column(
                            children: [
                              ListTile(
                                title: Text('Trang $pageNumber'),
                                selected: isCurrentPage,
                                trailing: isCurrentPage
                                    ? const Icon(Icons.check)
                                    : null,
                              ),
                              SizedBox(
                                height: 160,
                                child: PdfPageView(
                                  document: doc,
                                  pageNumber: pageNumber,
                                  maximumDpi: 100,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Book {
  final String title;
  final String assetPath;

  const _Book({required this.title, required this.assetPath});
}

class _BookCover extends StatefulWidget {
  final String assetPath;

  const _BookCover({required this.assetPath});

  @override
  State<_BookCover> createState() => _BookCoverState();
}

class _BookCoverState extends State<_BookCover> {
  @override
  Widget build(BuildContext context) {
    return PdfDocumentViewBuilder.asset(
      widget.assetPath,
      builder: (context, document) {
        if (document == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return PdfPageView(document: document, pageNumber: 1, maximumDpi: 120);
      },
    );
  }
}
