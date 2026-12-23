import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:openim_common/openim_common.dart';

import 'global_search_logic.dart';

class GlobalSearchPage extends StatelessWidget {
  final logic = Get.find<GlobalSearchLogic>();

  GlobalSearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return TouchCloseSoftKeyboard(
      child: Scaffold(
        backgroundColor: Styles.c_F8F9FA,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Styles.c_FFFFFF,
          elevation: 0,
          titleSpacing: 16.w,
          title: Row(
            children: [
              Expanded(
                child: SearchBox(
                  controller: logic.searchCtrl,
                  focusNode: logic.focusNode,
                  enabled: true,
                  autofocus: true,
                  hintText: StrRes.search,
                  onSubmitted: (_) => logic.search(),
                  onChanged: (_) => logic.onSearchChanged(),
                  onCleared: logic.clearList,
                ),
              ),
              12.horizontalSpace,
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: Get.back,
                child: StrRes.cancel.toText..style = Styles.ts_0089FF_16sp,
              ),
            ],
          ),
        ),
        body: Obx(
          () => Column(
            children: [
              _buildTabs(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: Styles.c_FFFFFF,
      height: 42.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(logic.tabs.length, (i) {
          final selected = logic.index.value == i;
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => logic.switchTab(i),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                logic.tabs[i].toText
                  ..style = selected ? Styles.ts_0089FF_14sp_medium : Styles.ts_8E9AB0_14sp,
                4.verticalSpace,
                Container(
                  width: 20.w,
                  height: 2.h,
                  color: selected ? Styles.c_0089FF : Colors.transparent,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBody() {
    if (logic.query.value.isEmpty) {
      return Center(
        child: StrRes.search.toText..style = Styles.ts_8E9AB0_14sp,
      );
    }
    if (logic.isSearching.value &&
        logic.contactsList.isEmpty &&
        logic.groupList.isEmpty &&
        logic.textSearchResultItems.isEmpty &&
        logic.fileMessageList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final tab = logic.index.value;
    final showContacts = tab == 0 || tab == 1;
    final showGroups = tab == 0 || tab == 2;
    final showMessages = tab == 0 || tab == 3;
    final showFiles = tab == 0 || tab == 4;

    final hasAny = (showContacts && logic.contactsList.isNotEmpty) ||
        (showGroups && logic.groupList.isNotEmpty) ||
        (showMessages && logic.textSearchResultItems.isNotEmpty) ||
        (showFiles && logic.fileMessageList.isNotEmpty);

    if (!hasAny) {
      return Center(
        child: StrRes.searchNotFound.toText..style = Styles.ts_8E9AB0_14sp,
      );
    }

    return ListView(
      padding: EdgeInsets.only(top: 10.h, bottom: 24.h),
      children: [
        if (showContacts && logic.contactsList.isNotEmpty)
          _buildSection(
            title: StrRes.globalSearchContacts,
            children: logic.contactsList
                .whereType<FriendInfo>()
                .map(_buildContactItem)
                .toList(),
          ),
        if (showGroups && logic.groupList.isNotEmpty)
          _buildSection(
            title: StrRes.globalSearchGroup,
            children: logic.groupList.map(_buildGroupItem).toList(),
          ),
        if (showMessages && logic.textSearchResultItems.isNotEmpty)
          _buildSection(
            title: StrRes.globalSearchChatHistory,
            children: logic.textSearchResultItems.map(_buildHistoryItem).toList(),
          ),
        if (showFiles && logic.fileMessageList.isNotEmpty)
          _buildSection(
            title: StrRes.globalSearchChatFile,
            children: logic.fileMessageList.map(_buildFileItem).toList(),
          ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      color: Styles.c_FFFFFF,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: title.toText..style = Styles.ts_8E9AB0_12sp,
          ),
          Divider(height: 1.h, color: Styles.c_E8EAEF),
          ...children,
        ],
      ),
    );
  }

  Widget _buildContactItem(FriendInfo info) {
    final displayName = info.getShowName();
    final hasRemark = info.remark != null && info.remark!.isNotEmpty && info.remark != info.nickname;
    return InkWell(
      onTap: () => logic.viewUserProfile(info),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            AvatarView(
              url: info.faceURL,
              text: displayName,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _highlightText(
                    text: displayName,
                    keyText: logic.searchKey,
                    style: Styles.ts_0C1C33_17sp,
                    keyStyle: Styles.ts_0089FF_17sp,
                  ),
                  if (hasRemark && info.nickname != null) ...[
                    2.verticalSpace,
                    _highlightText(
                      text: '${StrRes.nickname}: ${info.nickname!}',
                      keyText: logic.searchKey,
                      style: Styles.ts_8E9AB0_12sp,
                      keyStyle: Styles.ts_0089FF_12sp,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupItem(GroupInfo info) {
    return InkWell(
      onTap: () => logic.toGroupChat(info),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            AvatarView(
              url: info.faceURL,
              text: info.groupName,
              isGroup: true,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _highlightText(
                    text: info.groupName ?? '',
                    keyText: logic.searchKey,
                    style: Styles.ts_0C1C33_17sp,
                    keyStyle: Styles.ts_0089FF_17sp,
                  ),
                  2.verticalSpace,
                  '${info.memberCount ?? 0}人'.toText..style = Styles.ts_8E9AB0_12sp,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(SearchResultItems item) {
    final msgList = item.messageList ?? const <Message>[];
    final firstMsg = msgList.firstOrNull;
    final count = item.messageCount ?? msgList.length;
    final title = (item.showName?.isNotEmpty == true)
        ? item.showName!
        : (firstMsg?.senderNickname ?? item.conversationID ?? '');

    if (count <= 1 && firstMsg != null) {
      return _buildSingleHistoryRow(
        item: item,
        msg: firstMsg,
        title: title,
        avatarUrl: item.faceURL ?? firstMsg.senderFaceUrl,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              AvatarView(
                width: 32.w,
                height: 32.h,
                url: item.faceURL ?? firstMsg?.senderFaceUrl,
                text: title,
                isGroup: item.conversationType == ConversationType.superGroup,
              ),
              10.horizontalSpace,
              Expanded(
                child: '$title（$count条相关聊天记录）'.toText
                  ..style = Styles.ts_8E9AB0_12sp
                  ..maxLines = 1
                  ..overflow = TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        ...msgList.map((msg) {
          final sender = (msg.senderNickname?.isNotEmpty == true) ? msg.senderNickname! : title;
          return _buildSingleHistoryRow(
            item: item,
            msg: msg,
            title: sender,
            avatarUrl: msg.senderFaceUrl ?? item.faceURL,
            leftIndent: 28.w,
          );
        }),
      ],
    );
  }

  Widget _buildSingleHistoryRow({
    required SearchResultItems item,
    required Message msg,
    required String title,
    String? avatarUrl,
    double leftIndent = 16,
  }) {
    final subtitle = IMUtils.parseMsg(msg, isConversation: true);
    return InkWell(
      onTap: () => logic.toChatFromSearchItem(item, msg),
      child: Padding(
        padding: EdgeInsets.fromLTRB(leftIndent, 10.h, 16.w, 10.h),
        child: Row(
          children: [
            AvatarView(
              url: avatarUrl,
              text: title,
              isGroup: item.conversationType == ConversationType.superGroup,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title.toText
                    ..style = Styles.ts_0C1C33_17sp
                    ..maxLines = 1
                    ..overflow = TextOverflow.ellipsis,
                  2.verticalSpace,
                  _highlightText(
                    text: subtitle,
                    keyText: logic.searchKey,
                    style: Styles.ts_8E9AB0_14sp,
                    keyStyle: Styles.ts_0089FF_14sp,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            if (msg.sendTime != null) ...[
              8.horizontalSpace,
              IMUtils.getChatTimeline(msg.sendTime!).toText
                ..style = Styles.ts_8E9AB0_12sp,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFileItem(Message msg) {
    final fileName = msg.fileElem?.fileName ?? '';
    return InkWell(
      onTap: () {
        final cid = msg.groupID?.isNotEmpty == true
            ? 'sg_${msg.groupID}'
            : null;
        final item = SearchResultItems(
          conversationID: cid,
          messageCount: 1,
          messageList: [msg],
        );
        if (cid != null) {
          logic.toChatFromSearchItem(item, msg);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            AvatarView(
              url: msg.senderFaceUrl,
              text: msg.senderNickname,
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _highlightText(
                    text: fileName,
                    keyText: logic.searchKey,
                    style: Styles.ts_0C1C33_14sp,
                    keyStyle: Styles.ts_0089FF_14sp,
                    maxLines: 1,
                  ),
                  2.verticalSpace,
                  (msg.senderNickname ?? '').toText..style = Styles.ts_8E9AB0_12sp,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _highlightText({
    required String text,
    required String keyText,
    required TextStyle style,
    required TextStyle keyStyle,
    int? maxLines,
  }) {
    if (keyText.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : null,
      );
    }
    final lowerText = text.toLowerCase();
    final lowerKey = keyText.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final idx = lowerText.indexOf(lowerKey, start);
      if (idx < 0) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: style));
        }
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: style));
      }
      spans.add(TextSpan(text: text.substring(idx, idx + keyText.length), style: keyStyle));
      start = idx + keyText.length;
    }
    return RichText(
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
      text: TextSpan(children: spans),
    );
  }
}
