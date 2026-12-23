import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:openim_common/openim_common.dart';
import 'package:video_player/video_player.dart';

class ChatVideoPlayerPage extends StatefulWidget {
  const ChatVideoPlayerPage({
    super.key,
    required this.message,
  });

  final Message message;

  @override
  State<ChatVideoPlayerPage> createState() => _ChatVideoPlayerPageState();
}

class _ChatVideoPlayerPageState extends State<ChatVideoPlayerPage> {
  VideoPlayerController? _videoCtrl;
  ChewieController? _chewieCtrl;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final elem = widget.message.videoElem;
    if (elem == null) {
      setState(() => _errorText = 'Invalid video');
      return;
    }

    try {
      final localPath = elem.videoPath;
      final url = elem.videoUrl;
      if (localPath != null &&
          localPath.isNotEmpty &&
          await File(localPath).exists()) {
        _videoCtrl = VideoPlayerController.file(File(localPath));
      } else if (url != null && url.isNotEmpty) {
        _videoCtrl = VideoPlayerController.networkUrl(Uri.parse(url));
      } else {
        setState(() => _errorText = 'Video source not found');
        return;
      }

      await _videoCtrl!.initialize();
      if (!mounted) return;
      _chewieCtrl = ChewieController(
        videoPlayerController: _videoCtrl!,
        autoPlay: true,
        looping: false,
        allowFullScreen: false,
        showControlsOnInitialize: true,
      );
      setState(() {});
    } catch (e) {
      Logger.print('ChatVideoPlayerPage init error: $e');
      if (mounted) {
        setState(() => _errorText = 'Failed to play video');
      }
    }
  }

  @override
  void dispose() {
    _chewieCtrl?.dispose();
    _videoCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: _errorText != null
            ? Text(_errorText!, style: const TextStyle(color: Colors.white))
            : (_chewieCtrl != null
                ? Chewie(controller: _chewieCtrl!)
                : const CircularProgressIndicator(color: Colors.white)),
      ),
    );
  }
}
