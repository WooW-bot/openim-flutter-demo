import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:openim_common/openim_common.dart';

class ChatVoiceRecordBar extends StatefulWidget {
  const ChatVoiceRecordBar({
    super.key,
    required this.onFinished,
  });

  final void Function(int duration, String path) onFinished;

  @override
  State<ChatVoiceRecordBar> createState() => _ChatVoiceRecordBarState();
}

class _ChatVoiceRecordBarState extends State<ChatVoiceRecordBar> {
  VoiceRecord? _recorder;
  OverlayEntry? _overlayEntry;
  bool _isRecording = false;
  bool _isCancelling = false;
  int _duration = 0;
  double _startGlobalY = 0;

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = OverlayEntry(
      builder: (_) => _VoiceRecordHud(
        duration: _duration,
        isCancelling: _isCancelling,
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
  }

  void _updateOverlay() {
    _overlayEntry?.markNeedsBuild();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _startRecord(LongPressStartDetails details) async {
    _startGlobalY = details.globalPosition.dy;
    _isCancelling = false;
    _duration = 0;
    setState(() => _isRecording = true);

    Permissions.microphone(() async {
      if (!mounted || !_isRecording) return;
      _showOverlay();
      _recorder = VoiceRecord(
        maxRecordSec: 60,
        onDuration: (sec) {
          if (!mounted) return;
          _duration = sec;
          _updateOverlay();
        },
        onInterrupt: (sec, path) {
          _finishRecord(sec, path);
        },
        onFinished: (sec, path) {
          _finishRecord(sec, path);
        },
      );
      await _recorder?.start();
    });
  }

  void _moveRecord(LongPressMoveUpdateDetails details) {
    if (!_isRecording) return;
    final dy = _startGlobalY - details.globalPosition.dy;
    final cancelling = dy > 60;
    if (cancelling != _isCancelling) {
      _isCancelling = cancelling;
      _updateOverlay();
    }
  }

  Future<void> _stopRecord() async {
    if (!_isRecording) return;
    setState(() => _isRecording = false);
    _removeOverlay();
    await _recorder?.stop();
  }

  void _finishRecord(int sec, String path) {
    _removeOverlay();
    if (mounted && _isRecording) {
      setState(() => _isRecording = false);
    }
    if (_isCancelling) {
      _deleteTempFile(path);
      return;
    }
    if (sec < 1) {
      _deleteTempFile(path);
      final msg = Get.locale?.languageCode == 'en'
          ? 'Message too short'
          : '说话时间太短';
      IMViews.showToast(msg);
      return;
    }
    widget.onFinished(sec, path);
  }

  Future<void> _deleteTempFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeLabel = _isCancelling
        ? StrRes.liftFingerToCancelSend
        : (Get.locale?.languageCode == 'en'
            ? 'Release to send'
            : '松开 发送');

    return GestureDetector(
      onLongPressStart: _startRecord,
      onLongPressMoveUpdate: _moveRecord,
      onLongPressEnd: (_) => _stopRecord(),
      onLongPressCancel: _stopRecord,
      child: Container(
        height: 38.h,
        margin: EdgeInsets.symmetric(vertical: 10.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _isRecording ? Styles.c_E8EAEF : Styles.c_FFFFFF,
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Text(
          _isRecording ? activeLabel : StrRes.holdTalk,
          style: Styles.ts_0C1C33_14sp_medium,
        ),
      ),
    );
  }
}

class _VoiceRecordHud extends StatelessWidget {
  const _VoiceRecordHud({
    required this.duration,
    required this.isCancelling,
  });

  final int duration;
  final bool isCancelling;

  @override
  Widget build(BuildContext context) {
    final hint = isCancelling
        ? StrRes.liftFingerToCancelSend
        : (Get.locale?.languageCode == 'en'
            ? 'Slide up to cancel'
            : '上滑取消发送');

    return IgnorePointer(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 156.w,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: isCancelling
                  ? Colors.red.withValues(alpha: 0.85)
                  : Colors.black.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isCancelling ? Icons.undo : Icons.mic,
                  color: Colors.white,
                  size: 42.w,
                ),
                10.verticalSpace,
                Text(
                  '${duration.toString().padLeft(2, '0')}s',
                  style: Styles.ts_FFFFFF_17sp_semibold,
                ),
                8.verticalSpace,
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: Styles.ts_FFFFFF_12sp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
