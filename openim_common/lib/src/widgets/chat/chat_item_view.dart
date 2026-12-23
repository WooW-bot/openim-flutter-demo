import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_detector_v2/focus_detector_v2.dart';
import 'package:openim_common/openim_common.dart';
import 'package:rxdart/rxdart.dart';

import 'chat_notice_view.dart';

double maxWidth = 247.w;
double pictureWidth = 120.w;
double videoWidth = 120.w;
double locationWidth = 220.w;

BorderRadius borderRadius(bool isISend) => BorderRadius.only(
      topLeft: Radius.circular(isISend ? 6.r : 0),
      topRight: Radius.circular(isISend ? 0 : 6.r),
      bottomLeft: Radius.circular(6.r),
      bottomRight: Radius.circular(6.r),
    );

class MsgStreamEv<T> {
  final String id;
  final T value;

  MsgStreamEv({required this.id, required this.value});

  @override
  String toString() {
    return 'MsgStreamEv{msgId: $id, value: $value}';
  }
}

class CustomTypeInfo {
  final Widget customView;
  final bool needBubbleBackground;
  final bool needChatItemContainer;

  CustomTypeInfo(
    this.customView, [
    this.needBubbleBackground = true,
    this.needChatItemContainer = true,
  ]);
}

typedef CustomTypeBuilder = CustomTypeInfo? Function(
  BuildContext context,
  Message message,
);
typedef NotificationTypeBuilder = Widget? Function(
  BuildContext context,
  Message message,
);
typedef ItemViewBuilder = Widget? Function(
  BuildContext context,
  Message message,
);
typedef ItemVisibilityChange = void Function(
  Message message,
  bool visible,
);

class ChatItemView extends StatefulWidget {
  const ChatItemView({
    Key? key,
    this.mediaItemBuilder,
    this.itemViewBuilder,
    this.customTypeBuilder,
    this.notificationTypeBuilder,
    this.sendStatusSubject,
    this.visibilityChange,
    this.timelineStr,
    this.leftNickname,
    this.leftFaceUrl,
    this.rightNickname,
    this.rightFaceUrl,
    required this.message,
    this.textScaleFactor = 1.0,
    this.ignorePointer = false,
    this.showLeftNickname = true,
    this.showRightNickname = false,
    this.highlightColor,
    this.allAtMap = const {},
    this.patterns = const [],
    this.onTapLeftAvatar,
    this.onTapRightAvatar,
    this.onLongPressRightAvatar,
    this.onVisibleTrulyText,
    this.onFailedToResend,
    this.onClickItemView,
    required this.onTapUserProfile,
    this.canRevoke,
    this.onRevoke,
    this.onCopy,
    this.onReply,
    this.onDelete,
    this.onReEdit,
  }) : super(key: key);
  final ItemViewBuilder? mediaItemBuilder;
  final ItemViewBuilder? itemViewBuilder;
  final CustomTypeBuilder? customTypeBuilder;
  final NotificationTypeBuilder? notificationTypeBuilder;

  final Subject<MsgStreamEv<bool>>? sendStatusSubject;

  final ItemVisibilityChange? visibilityChange;
  final String? timelineStr;
  final String? leftNickname;
  final String? leftFaceUrl;
  final String? rightNickname;
  final String? rightFaceUrl;
  final Message message;

  final double textScaleFactor;
  final bool ignorePointer;
  final bool showLeftNickname;
  final bool showRightNickname;

  final Color? highlightColor;
  final Map<String, String> allAtMap;
  final List<MatchPattern> patterns;
  final Function()? onTapLeftAvatar;
  final Function()? onTapRightAvatar;
  final Function()? onLongPressRightAvatar;
  final Function(String? text)? onVisibleTrulyText;
  final Function()? onClickItemView;
  final ValueChanged<({String userID, String name, String? faceURL, String? groupID})> onTapUserProfile;

  final Function()? onFailedToResend;
  final bool Function()? canRevoke;
  final VoidCallback? onRevoke;
  final VoidCallback? onCopy;
  final VoidCallback? onReply;
  final VoidCallback? onDelete;
  final VoidCallback? onReEdit;
  @override
  State<ChatItemView> createState() => _ChatItemViewState();
}

class _ChatItemViewState extends State<ChatItemView> {
  final _popupCtrl = CustomPopupMenuController();

  Message get _message => widget.message;

  bool get _isISend => _message.sendID == OpenIM.iMManager.userID;

  @override
  void dispose() {
    _popupCtrl.dispose();
    super.dispose();
  }

  Widget _buildMenuButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        _popupCtrl.hideMenu();
        onTap();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon.toImage
              ..width = 18.w
              ..height = 18.w
              ..color = Colors.white,
            4.verticalSpace,
            Text(
              label,
              style: TextStyle(color: Colors.white, fontSize: 11.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLongPressMenu() {
    final items = <Widget>[
      if (widget.onCopy != null && _message.isTextType)
        _buildMenuButton(
          icon: ImageRes.menuCopy,
          label: StrRes.menuCopy,
          onTap: widget.onCopy!,
        ),
      if (widget.onReply != null)
        _buildMenuButton(
          icon: ImageRes.menuReply,
          label: StrRes.menuReply,
          onTap: widget.onReply!,
        ),
      if ((widget.canRevoke?.call() ?? false) && widget.onRevoke != null)
        _buildMenuButton(
          icon: ImageRes.menuRevoke,
          label: StrRes.menuRevoke,
          onTap: widget.onRevoke!,
        ),
      if (widget.onDelete != null)
        _buildMenuButton(
          icon: ImageRes.menuDel,
          label: StrRes.menuDel,
          onTap: widget.onDelete!,
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: const Color(0xFF4C4C4C),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FocusDetector(
      child: Container(
        color: widget.highlightColor,
        margin: EdgeInsets.only(bottom: 20.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Center(child: _child),
      ),
      onVisibilityLost: () {
        widget.visibilityChange?.call(widget.message, false);
      },
      onVisibilityGained: () {
        widget.visibilityChange?.call(widget.message, true);
      },
    );
  }

  Widget get _child => widget.itemViewBuilder?.call(context, _message) ?? _buildChildView();

  Widget _buildChildView() {
    Widget? child;
    String? senderNickname;
    String? senderFaceURL;
    bool isBubbleBg = false;
    /* if (_message.isCallType) {
    } else if (_message.isMeetingType) {
    } else if (_message.isDeletedByFriendType) {
    } else if (_message.isBlockedByFriendType) {
    } else if (_message.isEmojiType) {
    } else if (_message.isTagType) {
    }*/
    if (_message.isTextType) {
      isBubbleBg = true;
      child = ChatText(
        isISend: _isISend,
        text: _message.textElem!.content!,
        patterns: widget.patterns,
        textScaleFactor: widget.textScaleFactor,
        onVisibleTrulyText: widget.onVisibleTrulyText,
      );
    } else if (_message.contentType == MessageType.atText) {
      isBubbleBg = true;
      final atMap = IMUtils.getAtMapping(_message, widget.allAtMap);
      var displayText = _message.atTextElem?.text ?? '';
      final atPatterns = <MatchPattern>[];
      atMap.forEach((uid, name) {
        final mention = '@$name';
        displayText = displayText.replaceAll('@$uid', mention);
        atPatterns.add(MatchPattern(
          type: PatternType.custom,
          pattern: RegExp.escape(mention),
          style: _isISend
              ? Styles.ts_FFFFFF_17sp.copyWith(fontWeight: FontWeight.w600)
              : Styles.ts_0089FF_17sp,
        ));
      });
      child = ChatText(
        isISend: _isISend,
        text: displayText,
        patterns: [...widget.patterns, ...atPatterns],
        textScaleFactor: widget.textScaleFactor,
        onVisibleTrulyText: widget.onVisibleTrulyText,
      );
    } else if (_message.isPictureType || _message.isVideoType) {
      child = widget.mediaItemBuilder?.call(context, _message) ??
          (_message.isVideoType
              ? ChatVideoView(
                  isISend: _isISend,
                  message: _message,
                )
              : ChatPictureView(
                  isISend: _isISend,
                  message: _message,
                ));
    } else if (_message.isFileType) {
      child = ChatFileView(
        message: _message,
        isISend: _isISend,
        sendStatusStream: widget.sendStatusSubject,
      );
    } else if (_message.isLocationType) {
      child = ChatLocationView(
        message: _message,
        isISend: _isISend,
      );
    } else if (_message.isCardType) {
      child = ChatCardView(
        message: _message,
        isISend: _isISend,
      );
    } else if (_message.isVoiceType) {
      isBubbleBg = true;
      child = ChatVoiceView(
        message: _message,
        isISend: _isISend,
      );
    } else if (_message.isCustomType) {
      final info = widget.customTypeBuilder?.call(context, _message);
      if (info != null) {
        isBubbleBg = info.needBubbleBackground;
        child = info.customView;
        if (!info.needChatItemContainer) {
          return child;
        }
      }
    } else if (_message.contentType == MessageType.quote) {
      child = ChatQuoteView(
        message: _message,
        isISend: _isISend,
        textScaleFactor: widget.textScaleFactor,
        patterns: widget.patterns,
      );
    } else if (_message.isNotificationType) {
      if (_message.contentType == MessageType.groupInfoSetAnnouncementNotification) {
        final map = json.decode(_message.notificationElem!.detail!);
        final ntf = GroupNotification.fromJson(map);
        final noticeContent = ntf.group?.notification;
        senderNickname = ntf.opUser?.nickname;
        senderFaceURL = ntf.opUser?.faceURL;
        child = ChatNoticeView(isISend: _isISend, content: noticeContent!);
      } else {
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: ChatHintTextView(
            message: _message,
            onTapUserProfile: widget.onTapUserProfile,
            onReEdit: widget.onReEdit,
          ),
        );
      }
    }

    senderNickname ??= widget.leftNickname ?? _message.senderNickname;
    senderFaceURL ??= widget.leftFaceUrl ?? _message.senderFaceUrl;
    return child = ChatItemContainer(
      id: _message.clientMsgID!,
      isISend: _isISend,
      leftNickname: senderNickname,
      leftFaceUrl: senderFaceURL,
      rightNickname: widget.rightNickname ?? OpenIM.iMManager.userInfo.nickname,
      rightFaceUrl: widget.rightFaceUrl ?? OpenIM.iMManager.userInfo.faceURL,
      showLeftNickname: widget.showLeftNickname,
      showRightNickname: widget.showRightNickname,
      timelineStr: widget.timelineStr,
      timeStr: IMUtils.getChatTimeline(_message.sendTime!, 'HH:mm:ss'),
      hasRead: _message.isRead!,
      isSending: _message.isVideoType ? false : _message.status == MessageStatus.sending,
      isSendFailed: _message.status == MessageStatus.failed,
      isBubbleBg: child == null ? true : isBubbleBg,
      ignorePointer: widget.ignorePointer,
      sendStatusStream: widget.sendStatusSubject,
      onFailedToResend: widget.onFailedToResend,
      readTagView: (_isISend &&
              _message.isSingleChat &&
              !_message.isNotificationType &&
              (_message.status == MessageStatus.succeeded || (_message.seq ?? 0) > 0))
          ? ChatReadTagView(message: _message)
          : null,
      popupMenuController: _popupCtrl,
      popupMenuBuilder: (widget.onCopy != null ||
              widget.onReply != null ||
              widget.onRevoke != null ||
              widget.onDelete != null)
          ? _buildLongPressMenu
          : null,
      onLongPressRightAvatar: widget.onLongPressRightAvatar,
      onTapLeftAvatar: widget.onTapLeftAvatar,
      onTapRightAvatar: widget.onTapRightAvatar,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.onClickItemView,
        child: child ?? ChatText(text: StrRes.unsupportedMessage),
      ),
    );
  }
}
