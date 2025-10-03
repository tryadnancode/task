import 'dart:async';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../model/post.dart';

typedef OnTapPost = Future<void> Function(Post post);
typedef OnUpdateTimer = Future<void> Function(Post post, int remaining);
typedef OnMarkRead = Future<void> Function(Post post);

class PostListItem extends StatefulWidget {
  final Post post;
  final OnTapPost onTap;
  final OnUpdateTimer onUpdateTimer;
  final OnMarkRead onMarkRead;
  const PostListItem({
    super.key,
    required this.post,
    required this.onTap,
    required this.onUpdateTimer,
    required this.onMarkRead,
  });

  @override
  State<PostListItem> createState() => _PostListItemState();
}

class _PostListItemState extends State<PostListItem> {
  late int remaining;
  Timer? _ticker;
  bool _visible = false;
  bool _pausedByTap = false;

  @override
  void initState() {
    super.initState();
    remaining = widget.post.timerRemaining;
  }

  @override
  void didUpdateWidget(covariant PostListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.timerRemaining != widget.post.timerRemaining) {
      setState(() {
        remaining = widget.post.timerRemaining;
      });
    }
  }

  void _startTicker() {
    if (_ticker != null) return;
    _ticker = Timer.periodic(Duration(seconds: 1), (t) {
      if (!_visible || _pausedByTap) return;
      if (remaining > 0) {
        setState(() => remaining -= 1);
        widget.onUpdateTimer(widget.post, remaining);
      } else {
        _stopTicker();
      }
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    final visible = info.visibleFraction > 0;
    _visible = visible;
    if (_visible && !_pausedByTap) {
      _startTicker();
    } else {
      _stopTicker();
    }
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }

  Future<void> _onTap() async {
    _pausedByTap = true;
    _stopTicker();
    await widget.onMarkRead(widget.post);
    await widget.onTap(widget.post);
    _pausedByTap = false;
    if (_visible) _startTicker();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.post.isRead ? Colors.white : const Color(0xFFFFF9C4);
    return VisibilityDetector(
      key: Key('post-${widget.post.id}'),
      onVisibilityChanged: _handleVisibilityChanged,
      child: InkWell(
        onTap: _onTap,
        child: Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: bg,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.post.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.post.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.timer, size: 20, color: Colors.grey),
                      const SizedBox(height: 4),
                      Text(
                        '$remaining s',
                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
