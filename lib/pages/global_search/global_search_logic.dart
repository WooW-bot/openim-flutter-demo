import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:get/get.dart';
import 'package:openim_common/openim_common.dart';
import 'package:pull_to_refresh_new/pull_to_refresh.dart';

import '../../routes/app_navigator.dart';
import '../conversation/conversation_logic.dart';

class GlobalSearchLogic extends CommonSearchLogic {
  final conversationLogic = Get.find<ConversationLogic>();
  final textMessageRefreshCtrl = RefreshController();
  final fileMessageRefreshCtrl = RefreshController();
  final contactsList = <dynamic>[].obs;
  final groupList = <GroupInfo>[].obs;
  final textSearchResultItems = <SearchResultItems>[].obs;

  final fileMessageList = <Message>[].obs;
  final index = 0.obs;
  final tabs = [
    StrRes.globalSearchAll,
    StrRes.globalSearchContacts,
    StrRes.globalSearchGroup,
    StrRes.globalSearchChatHistory,
    StrRes.globalSearchChatFile,
  ];

  int textMessagePageIndex = 1;
  int fileMessagePageIndex = 1;
  int count = 20;
  final query = ''.obs;
  final isSearching = false.obs;
  Timer? _debounce;

  @override
  void onClose() {
    _debounce?.cancel();
    textMessageRefreshCtrl.dispose();
    fileMessageRefreshCtrl.dispose();
    super.onClose();
  }

  switchTab(int index) {
    this.index.value = index;
  }

  void onSearchChanged() {
    _debounce?.cancel();
    final key = searchKey;
    query.value = key;
    if (key.isEmpty) {
      clearList();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), search);
  }

  Future<void> search() async {
    final key = searchKey;
    query.value = key;
    if (key.isEmpty) {
      clearList();
      return;
    }
    isSearching.value = true;
    textMessagePageIndex = 1;
    fileMessagePageIndex = 1;
    try {
      final results = await Future.wait([
        searchFriend().catchError((e) {
          Logger.print('global searchFriend error: $e');
          return <FriendInfo>[];
        }),
        searchGroup().catchError((e) {
          Logger.print('global searchGroup error: $e');
          return <GroupInfo>[];
        }),
        searchTextMessage(pageIndex: textMessagePageIndex, count: count).catchError((e) {
          Logger.print('global searchTextMessage error: $e');
          return SearchResult();
        }),
        searchFileMessage(pageIndex: fileMessagePageIndex, count: count).catchError((e) {
          Logger.print('global searchFileMessage error: $e');
          return SearchResult();
        }),
      ]);
      if (searchKey != key) return;
      contactsList.assignAll(results[0] as List<FriendInfo>);
      groupList.assignAll(results[1] as List<GroupInfo>);
      final textResult = results[2] as SearchResult;
      textSearchResultItems.assignAll(textResult.searchResultItems ?? const []);
      final fileResult = results[3] as SearchResult;
      final files = <Message>[];
      for (final item in fileResult.searchResultItems ?? const <SearchResultItems>[]) {
        files.addAll(item.messageList ?? const <Message>[]);
      }
      fileMessageList.assignAll(files);
    } finally {
      if (searchKey == key) {
        isSearching.value = false;
      }
    }
  }

  void viewUserProfile(FriendInfo info) {
    final uid = info.userID;
    if (uid == null || uid.isEmpty) return;
    AppNavigator.startUserProfilePane(
      userID: uid,
      nickname: info.nickname,
      faceURL: info.faceURL,
    );
  }

  void toGroupChat(GroupInfo info) {
    conversationLogic.toChat(
      groupID: info.groupID,
      sessionType: info.groupType ?? ConversationType.superGroup,
    );
  }

  Future<void> toChatFromSearchItem(SearchResultItems item, Message msg) async {
    final cid = item.conversationID;
    if (cid == null || cid.isEmpty) return;
    final list = await OpenIM.iMManager.conversationManager.getMultipleConversation(
      conversationIDList: [cid],
    );
    final conv = list.firstOrNull;
    if (conv != null) {
      conversationLogic.toChat(conversationInfo: conv, searchMessage: msg);
    }
  }

  void expandChatHistory(SearchResultItems item) {
    AppNavigator.startExpandChatHistory(
      searchResultItems: item,
      defaultSearchKey: searchKey,
    );
  }

  @override
  void clearList() {
    query.value = searchKey;
    isSearching.value = false;
    contactsList.clear();
    groupList.clear();
    textSearchResultItems.clear();
    fileMessageList.clear();
  }
}

abstract class CommonSearchLogic extends GetxController {
  final searchCtrl = TextEditingController();
  final focusNode = FocusNode();

  void clearList();

  @override
  void onInit() {
    searchCtrl.addListener(_clearInput);
    super.onInit();
  }

  @override
  void onClose() {
    focusNode.dispose();
    searchCtrl.dispose();
    super.onClose();
  }

  _clearInput() {
    if (searchKey.isEmpty) {
      clearList();
    }
  }

  String get searchKey => searchCtrl.text.trim();

  Future<List<FriendInfo>> searchFriend() =>
      OpenIM.iMManager.friendshipManager
          .searchFriends(
            keywordList: [searchKey],
            isSearchUserID: true,
            isSearchNickname: true,
            isSearchRemark: true,
          )
          .then((list) => list.map((e) => FriendInfo.fromJson(e.toJson())).toList());

  Future<List<GroupInfo>> searchGroup() => OpenIM.iMManager.groupManager
      .searchGroups(keywordList: [searchCtrl.text.trim()], isSearchGroupName: true, isSearchGroupID: true);

  Future<SearchResult> searchTextMessage({
    int pageIndex = 1,
    int count = 20,
  }) =>
      OpenIM.iMManager.messageManager.searchLocalMessages(
        keywordList: [searchKey],
        messageTypeList: [MessageType.text, MessageType.atText],
        pageIndex: pageIndex,
        count: count,
      );

  Future<SearchResult> searchFileMessage({
    int pageIndex = 1,
    int count = 20,
  }) =>
      OpenIM.iMManager.messageManager.searchLocalMessages(
        keywordList: [searchKey],
        messageTypeList: [MessageType.file],
        pageIndex: pageIndex,
        count: count,
      );

  String? parseID(e) {
    if (e is ConversationInfo) {
      return e.isSingleChat ? e.userID : e.groupID;
    } else if (e is GroupInfo) {
      return e.groupID;
    } else if (e is UserInfo) {
      return e.userID;
    } else if (e is FriendInfo) {
      return e.userID;
    } else {
      return null;
    }
  }

  String? parseNickname(e) {
    if (e is ConversationInfo) {
      return e.showName;
    } else if (e is GroupInfo) {
      return e.groupName;
    } else if (e is UserInfo) {
      return e.nickname;
    } else if (e is FriendInfo) {
      return e.nickname;
    } else {
      return null;
    }
  }

  String? parseFaceURL(e) {
    if (e is ConversationInfo) {
      return e.faceURL;
    } else if (e is GroupInfo) {
      return e.faceURL;
    } else if (e is UserInfo) {
      return e.faceURL;
    } else if (e is FriendInfo) {
      return e.faceURL;
    } else {
      return null;
    }
  }
}
