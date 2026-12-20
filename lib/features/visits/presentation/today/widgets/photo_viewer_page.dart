import 'dart:io';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:material_ui/material_ui.dart';

class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({
    required this.title,
    required this.paths,
    this.initialIndex = 0,
    super.key,
  });

  final String title;
  final List<String> paths;
  final int initialIndex;

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      backgroundColor: Colors.black,
      appBar: AdaptiveAppBar(
        title: '${widget.title} · ${_index + 1}/${widget.paths.length}',
        useNativeToolbar: true,
        tintColor: Colors.white,
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.paths.length,
        onPageChanged: (value) => setState(() => _index = value),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.file(File(widget.paths[index]), fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}
