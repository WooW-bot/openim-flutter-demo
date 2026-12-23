import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:openim_common/openim_common.dart';

class VoicePlayerManager {
  VoicePlayerManager._();
  static final VoicePlayerManager instance = VoicePlayerManager._();

  final AudioPlayer _player = AudioPlayer();
  final ValueNotifier<String?> playingMsgId = ValueNotifier<String?>(null);
  StreamSubscription<PlayerState>? _stateSub;

  void _ensureListener() {
    _stateSub ??= _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        playingMsgId.value = null;
      }
    });
  }

  Future<void> togglePlay(Message message) async {
    _ensureListener();
    final msgId = message.clientMsgID ?? message.soundElem?.sourceUrl;
    if (msgId == null) return;

    if (playingMsgId.value == msgId) {
      await stop();
      return;
    }

    await stop();
    final elem = message.soundElem;
    if (elem == null) return;

    try {
      playingMsgId.value = msgId;
      final localPath = elem.soundPath;
      if (localPath != null &&
          localPath.isNotEmpty &&
          await File(localPath).exists()) {
        await _player.setFilePath(localPath);
      } else if (elem.sourceUrl != null && elem.sourceUrl!.isNotEmpty) {
        await _player.setUrl(elem.sourceUrl!);
      } else {
        playingMsgId.value = null;
        return;
      }
      await _player.play();
    } catch (e) {
      Logger.print('VoicePlayerManager play error: $e');
      playingMsgId.value = null;
    }
  }

  Future<void> stop() async {
    playingMsgId.value = null;
    try {
      if (_player.playing) {
        await _player.stop();
      }
    } catch (_) {}
  }
}

class ChatVoiceView extends StatefulWidget {
  const ChatVoiceView({
    super.key,
    required this.message,
    required this.isISend,
  });

  final Message message;
  final bool isISend;

  @override
  State<ChatVoiceView> createState() => _ChatVoiceViewState();
}

class _ChatVoiceViewState extends State<ChatVoiceView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  String get _msgKey =>
      widget.message.clientMsgID ??
      widget.message.soundElem?.sourceUrl ??
      widget.message.hashCode.toString();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      lowerBound: 0.3,
      upperBound: 1.0,
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = (widget.message.soundElem?.duration ?? 1).clamp(1, 60);
    final bubbleWidth = (60 + duration * 2).clamp(60, 180).w;

    return ValueListenableBuilder<String?>(
      valueListenable: VoicePlayerManager.instance.playingMsgId,
      builder: (context, playingId, _) {
        final isPlaying = playingId == _msgKey;
        if (isPlaying && !_pulseCtrl.isAnimating) {
          _pulseCtrl.repeat(reverse: true);
        } else if (!isPlaying && _pulseCtrl.isAnimating) {
          _pulseCtrl.stop();
          _pulseCtrl.value = 1.0;
        }

        final icon = (widget.isISend ? ImageRes.voiceBlue : ImageRes.voiceBlack)
            .toImage
          ..width = 18.w
          ..height = 18.w;

        final animatedIcon = isPlaying
            ? FadeTransition(opacity: _pulseCtrl, child: icon)
            : icon;

        final durationText = Text(
          '$duration"',
          style: Styles.ts_0C1C33_14sp,
        );

        return SizedBox(
          width: bubbleWidth,
          child: Row(
            mainAxisAlignment: widget.isISend
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: widget.isISend
                ? [
                    durationText,
                    6.horizontalSpace,
                    Transform.flip(flipX: true, child: animatedIcon),
                  ]
                : [
                    animatedIcon,
                    6.horizontalSpace,
                    durationText,
                  ],
          ),
        );
      },
    );
  }
}
