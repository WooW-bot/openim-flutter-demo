import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:openim/core/controller/im_controller.dart';
import 'package:openim_common/openim_common.dart';
import 'package:sprintf/sprintf.dart';

import 'conversation_logic.dart';

class ConversationPage extends StatelessWidget {
  final logic = Get.find<ConversationLogic>();
  final im = Get.find<IMController>();

  ConversationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          backgroundColor: Styles.c_F8F9FA,
          appBar: TitleBar.conversation(
              statusStr: logic.imSdkStatus,
              isFailed: logic.isFailedSdkStatus,
              popCtrl: logic.popCtrl,
              onAddFriend: logic.addFriend,
              onAddGroup: logic.addGroup,
              onCreateGroup: logic.createGroup,
              onScan: logic.scanQrcode,
              left: Expanded(
                flex: 2,
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    AvatarView(
                      width: 42.w,
                      height: 42.h,
                      text: im.userInfo.value.nickname,
                      url: im.userInfo.value.faceURL,
                    ),
                    10.horizontalSpace,
                    if (null != im.userInfo.value.nickname)
                      Flexible(
                        child: im.userInfo.value.nickname!.toText
                          ..style = Styles.ts_0C1C33_17sp
                          ..maxLines = 1
                          ..overflow = TextOverflow.ellipsis,
                      ),
                    10.horizontalSpace,
                    if (null != logic.imSdkStatus && (!logic.reInstall || logic.isFailedSdkStatus))
                      Flexible(
                          child: SyncStatusView(
                        isFailed: logic.isFailedSdkStatus,
                        statusStr: logic.imSdkStatus!,
                      )),
                  ],
                ),
              )),
          body: Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: logic.globalSearch,
                child: Container(
                  color: Styles.c_FFFFFF,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: SearchBox(
                    hintText: StrRes.search,
                  ),
                ),
              ),
              Expanded(
                  child: ListView.builder(
                    itemBuilder: (_, index) => _buildItemView(
                      logic.list.elementAt(index),
                    ),
                    itemCount: logic.list.length,
                  
                ),
              ),
            ],
          ),
        ));
  }

  Widget _buildItemView(ConversationInfo info) {
    final isMuted = logic.isNotDisturb(info);
    final unreadCount = logic.getUnreadCount(info);
    return Ink(
      color: info.isPinned == true ? const Color(0xFFF2F3F5) : Styles.c_FFFFFF,
      child: GestureDetector(
        onLongPressStart: (details) => _showItemMenu(details.globalPosition, info),
        child: InkWell(
          onTap: () => logic.toChat(conversationInfo: info),
        child: Stack(
          children: [
            Container(
              height: 68,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AvatarView(
                        width: 48.w,
                        height: 48.h,
                        text: logic.getShowName(info),
                        url: info.faceURL,
                        isGroup: logic.isGroupChat(info),
                        textStyle: Styles.ts_FFFFFF_14sp_medium,
                      ),
                      if (isMuted && unreadCount > 0)
                        Positioned(
                          top: -2.h,
                          right: -2.w,
                          child: Container(
                            width: 9.w,
                            height: 9.w,
                            decoration: BoxDecoration(
                              color: Styles.c_FF381F,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: info.isPinned == true
                                    ? const Color(0xFFF2F3F5)
                                    : Styles.c_FFFFFF,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  12.horizontalSpace,
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 180.w),
                              child: logic.getShowName(info).toText
                                ..style = Styles.ts_0C1C33_17sp
                                ..maxLines = 1
                                ..overflow = TextOverflow.ellipsis,
                            ),
                            const Spacer(),
                            logic.getTime(info).toText..style = Styles.ts_8E9AB0_12sp,
                          ],
                        ),
                        3.verticalSpace,
                        Row(
                          children: [
                            Expanded(
                              child: MatchTextView(
                                text: logic.getContent(info),
                                textStyle: Styles.ts_8E9AB0_14sp,
                                prefixSpan: TextSpan(
                                  text: '',
                                  children: [
                                    if (unreadCount > 0)
                                      TextSpan(
                                        text: '[${sprintf(StrRes.nPieces, [unreadCount])}] ',
                                        style: Styles.ts_8E9AB0_14sp,
                                      ),
                                    if (logic.hasDraft(info))
                                      TextSpan(
                                        text: '[${StrRes.draftText}] ',
                                        style: TextStyle(
                                          color: Styles.c_FF381F,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    TextSpan(
                                      text: logic.getPrefixTag(info),
                                      style: Styles.ts_0089FF_14sp,
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            8.horizontalSpace,
                            if (isMuted)
                              Icon(
                                Icons.notifications_off_outlined,
                                size: 16.w,
                                color: Styles.c_8E9AB0,
                              )
                            else
                              UnreadCountView(count: unreadCount),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Future<void> _showItemMenu(Offset globalPosition, ConversationInfo info) async {
    final isPinned = info.isPinned == true;
    final isMuted = logic.isNotDisturb(info);
    final unreadCount = logic.getUnreadCount(info);
    final action = await showMenu<String>(
      context: Get.context!,
      position: RelativeRect.fromLTRB(
        globalPosition.dx,
        globalPosition.dy,
        globalPosition.dx,
        globalPosition.dy,
      ),
      color: Styles.c_FFFFFF,
      items: [
        PopupMenuItem<String>(
          value: 'pin',
          child: (isPinned ? StrRes.cancelTop : StrRes.top).toText
            ..style = Styles.ts_0C1C33_14sp,
        ),
        PopupMenuItem<String>(
          value: 'mute',
          child: (isMuted ? '${StrRes.cancel}${StrRes.messageNotDisturb}' : StrRes.messageNotDisturb).toText
            ..style = Styles.ts_0C1C33_14sp,
        ),
        if (unreadCount > 0)
          PopupMenuItem<String>(
            value: 'read',
            child: StrRes.markHasRead.toText..style = Styles.ts_0C1C33_14sp,
          ),
        PopupMenuItem<String>(
          value: 'delete',
          child: StrRes.delete.toText..style = Styles.ts_FF381F_14sp,
        ),
      ],
    );
    if (action == 'pin') {
      await logic.togglePinConversation(info);
    } else if (action == 'mute') {
      await logic.toggleNotDisturbConversation(info);
    } else if (action == 'read') {
      await logic.markConversationAsRead(info);
    } else if (action == 'delete') {
      await logic.deleteConversation(info);
    }
  }
}
