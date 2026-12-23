import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:openim_common/openim_common.dart';

class ChatVideoView extends StatelessWidget {
  const ChatVideoView({
    super.key,
    required this.message,
    required this.isISend,
  });

  final Message message;
  final bool isISend;

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final elem = message.videoElem;
    final w = (elem?.snapshotWidth ?? 0).toDouble();
    final h = (elem?.snapshotHeight ?? 0).toDouble();
    final double displayWidth;
    final double displayHeight;
    if (w > 0 && h > 0) {
      final ratio = w / h;
      displayWidth = 140.w;
      displayHeight = (displayWidth / ratio).clamp(80.h, 220.h);
    } else {
      displayWidth = 140.w;
      displayHeight = 180.h;
    }

    final snapshotPath = elem?.snapshotPath;
    final snapshotUrl = elem?.snapshotUrl;
    final hasLocalThumb =
        snapshotPath != null && snapshotPath.isNotEmpty && File(snapshotPath).existsSync();
    final isSending = isISend && message.status == MessageStatus.sending;

    Widget thumb;
    if (hasLocalThumb) {
      thumb = Image.file(
        File(snapshotPath),
        width: displayWidth,
        height: displayHeight,
        fit: BoxFit.cover,
      );
    } else if (snapshotUrl != null && snapshotUrl.isNotEmpty) {
      thumb = ImageUtil.networkImage(
        url: snapshotUrl,
        width: displayWidth,
        height: displayHeight,
        fit: BoxFit.cover,
      );
    } else {
      thumb = Container(
        width: displayWidth,
        height: displayHeight,
        color: Styles.c_0C1C33,
      );
    }

    return Container(
      width: displayWidth,
      height: displayHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: borderRadius(isISend),
        border: Border.all(color: Styles.c_E8EAEF, width: 0.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          thumb,
          if (isSending)
            Container(
              color: Colors.black38,
              alignment: Alignment.center,
              child: const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 30.w,
              ),
            ),
          if ((elem?.duration ?? 0) > 0)
            Positioned(
              right: 6.w,
              bottom: 6.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  _formatDuration(elem!.duration!),
                  style: TextStyle(color: Colors.white, fontSize: 10.sp),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
