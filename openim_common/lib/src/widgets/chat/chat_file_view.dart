import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:openim_common/openim_common.dart';

class ChatFileView extends StatefulWidget {
  const ChatFileView({
    super.key,
    required this.message,
    required this.isISend,
    this.sendStatusStream,
  });

  final Message message;
  final bool isISend;
  final Stream<MsgStreamEv<bool>>? sendStatusStream;

  @override
  State<ChatFileView> createState() => _ChatFileViewState();
}

class _ChatFileViewState extends State<ChatFileView> {
  StreamSubscription<MsgStreamEv<bool>>? _sendSub;

  String get _msgKey =>
      widget.message.clientMsgID ??
      widget.message.fileElem?.sourceUrl ??
      widget.message.hashCode.toString();

  @override
  void initState() {
    super.initState();
    _listenSendStatus();
    _syncLocalAvailability();
  }

  @override
  void didUpdateWidget(covariant ChatFileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sendStatusStream != widget.sendStatusStream) {
      _sendSub?.cancel();
      _listenSendStatus();
    }
    if (oldWidget.message.clientMsgID != widget.message.clientMsgID ||
        oldWidget.message.fileElem?.filePath !=
            widget.message.fileElem?.filePath) {
      _syncLocalAvailability();
    }
  }

  @override
  void dispose() {
    _sendSub?.cancel();
    super.dispose();
  }

  void _listenSendStatus() {
    _sendSub = widget.sendStatusStream?.listen((ev) {
      if (ev.id == widget.message.clientMsgID && mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _syncLocalAvailability() async {
    final notifier = IMUtils.fileDownloadProgress(_msgKey);
    if (notifier.value != null && notifier.value! < 1.0) return;
    final available = await IMUtils.resolveAvailableFilePath(widget.message);
    if (available != null) {
      notifier.value = 1.0;
    }
  }

  String _fileIcon(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) return ImageRes.filePdf;
    if (lower.endsWith('.doc') || lower.endsWith('.docx')) {
      return ImageRes.fileWord;
    }
    if (lower.endsWith('.xls') || lower.endsWith('.xlsx')) {
      return ImageRes.fileExcel;
    }
    if (lower.endsWith('.ppt') || lower.endsWith('.pptx')) {
      return ImageRes.filePpt;
    }
    if (lower.endsWith('.zip') ||
        lower.endsWith('.rar') ||
        lower.endsWith('.7z') ||
        lower.endsWith('.tar') ||
        lower.endsWith('.gz')) {
      return ImageRes.fileZip;
    }
    return ImageRes.fileUnknown;
  }

  @override
  Widget build(BuildContext context) {
    final elem = widget.message.fileElem;
    final fileName = elem?.fileName ?? '';
    final fileSize = elem?.fileSize ?? 0;
    final isSending =
        widget.isISend && widget.message.status == MessageStatus.sending;
    final isFailed =
        widget.isISend && widget.message.status == MessageStatus.failed;

    return ValueListenableBuilder<double?>(
      valueListenable: IMUtils.fileDownloadProgress(_msgKey),
      builder: (context, progress, _) {
        final isDownloading = !isSending && progress != null && progress < 1.0;
        final isDownloaded = progress != null && progress >= 1.0;
        final sizeText = IMUtils.formatBytes(fileSize);
        final String statusText;
        if (isSending) {
          statusText = ' · Sending...';
        } else if (isFailed) {
          statusText = ' · ${StrRes.sendFailed}';
        } else if (isDownloading) {
          statusText = ' · ${(progress * 100).toInt()}%';
        } else if (isDownloaded) {
          statusText = '';
        } else {
          statusText = ' · ${StrRes.download}';
        }

        return Container(
          width: 220.w,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Styles.c_FFFFFF,
            borderRadius: borderRadius(widget.isISend),
            border: Border.all(color: Styles.c_E8EAEF, width: 0.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          fileName.isNotEmpty ? fileName : 'File',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Styles.ts_0C1C33_14sp,
                        ),
                        6.verticalSpace,
                        Text(
                          '$sizeText$statusText',
                          style: isFailed
                              ? Styles.ts_FF381F_12sp
                              : Styles.ts_8E9AB0_12sp,
                        ),
                      ],
                    ),
                  ),
                  10.horizontalSpace,
                  _fileIcon(fileName).toImage
                    ..width = 38.w
                    ..height = 44.h,
                ],
              ),
              if (isSending || isDownloading) ...[
                8.verticalSpace,
                ClipRRect(
                  borderRadius: BorderRadius.circular(2.r),
                  child: LinearProgressIndicator(
                    value: isDownloading && progress > 0 ? progress : null,
                    minHeight: 3.h,
                    backgroundColor: Styles.c_E8EAEF,
                    valueColor: AlwaysStoppedAnimation<Color>(Styles.c_0089FF),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
