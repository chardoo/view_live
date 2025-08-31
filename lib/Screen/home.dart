import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  final videos = const [
    "https://www.youtube.com/watch?v=SWdekHBnMks",
    "https://www.youtube.com/watch?v=SWdekHBnMks",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live views")),
      body: MasonryGridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        itemCount: 1,
        addAutomaticKeepAlives: true, // helps keep children alive
        itemBuilder: (context, index) {
          return SizedBox(
            height: 300,
            // use a stable key if you need one: ValueKey(index)
            child: IframeCell(videoUrl: videos[index]),
          );
        },
      ),
    );
  }
}

class IframeCell extends StatefulWidget {
  final String videoUrl;
  const IframeCell({super.key, required this.videoUrl});

  @override
  State<IframeCell> createState() => _IframeCellState();
}

class _IframeCellState extends State<IframeCell>
    with AutomaticKeepAliveClientMixin {
  late final WebViewController _controller;

  // Keep cells alive inside scrollables so the platform view isn’t re-created.
  @override
  bool get wantKeepAlive => true;



  @override
  void initState() {
    super.initState();

    final embedUrl = widget.videoUrl;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (req) {
            // stay inside the embed—block navigations back to the watch page
            if (req.url.contains('youtube.com/watch')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(embedUrl));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // important with AutomaticKeepAliveClientMixin
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: WebViewWidget(controller: _controller),
    );
  }
}
