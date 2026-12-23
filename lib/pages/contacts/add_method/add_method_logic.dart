import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:get/get.dart';
import 'package:openim/pages/contacts/add_by_search/add_by_search_logic.dart';
import 'package:openim/pages/contacts/contacts_logic.dart';
import 'package:openim/routes/app_navigator.dart';
import 'package:openim_common/openim_common.dart';

class AddContactsMethodLogic extends GetxController {
  
  addFriend() =>
      AppNavigator.startAddContactsBySearch(searchType: SearchType.user);

  createGroup() => AppNavigator.startCreateGroup(
      defaultCheckedList: [OpenIM.iMManager.userInfo]);

  addGroup() =>
      AppNavigator.startAddContactsBySearch(searchType: SearchType.group);

  void scanQrcode() {
    Get.find<ContactsLogic>();
    Get.to(() => const ScanQrcodePage());
  }
}
