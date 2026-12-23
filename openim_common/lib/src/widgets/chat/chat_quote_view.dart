import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:openim_common/openim_common.dart';

class ChatQuoteView extends StatelessWidget {
  const ChatQuoteView({
    super.key,
    required this.message,
    required this.isISend,
    this.textScaleFactor = 1.0,
    this.patterns = const [],
  });

  final Message message;
  final bool isISend;
  final double textScaleFactor;
  final List<MatchPattern> patterns;

  @override
  Widget build(BuildContext context) {
    final quoteElem = message.quoteElem;
    final replyText = quoteElem?.text ?? '';
    final quotedMsg = quoteElem?.quoteMessage;

    final String quotedSummary;
    if (quotedMsg == null) {
      quotedSummary = StrRes.quoteContentBeRevoked;
    } else if (quotedMsg.contentType == MessageType.revokeMessageNotification) {
      quotedSummary = StrRes.quoteContentBeRevoked;
    } else {
      final sender = (quotedMsg.senderNickname ?? '').trim();
      final body = IMUtils.parseMsg(quotedMsg);
      quotedSummary = sender.isNotEmpty ? '$sender: $body' : body;
    }

    final thumbUrl = quotedMsg?.isPictureType == true
        ? (quotedMsg?.pictureElem?.snapshotPicture?.url ??
            quotedMsg?.pictureElem?.sourcePicture?.url)
        : (quotedMsg?.isVideoType == true
            ? quotedMsg?.videoElem?.snapshotUrl
            : null);

    return Column(
      crossAxisAlignment:
          isISend ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChatBubble(
          bubbleType: isISend ? BubbleType.send : BubbleType.receiver,
          child: ChatText(
            isISend: isISend,
            text: replyText,
            patterns: patterns,
            textScaleFactor: textScaleFactor,
          ),
        ),
        4.verticalSpace,
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: quotedMsg == null
              ? null
              : () => IMUtils.parseClickEvent(quotedMsg),
          child: Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EAEF),
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    quotedSummary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.ts_8E9AB0_12sp,
                  ),
                ),
                if (thumbUrl != null && thumbUrl.isNotEmpty) ...[
                  6.horizontalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3.r),
                    child: ImageUtil.networkImage(
                      url: thumbUrl,
                      width: 28.w,
                      height: 28.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
