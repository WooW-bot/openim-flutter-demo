import 'package:flutter/material.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:openim_common/openim_common.dart';

class ChatCardView extends StatelessWidget {
  const ChatCardView({
    super.key,
    required this.message,
    required this.isISend,
  });

  final Message message;
  final bool isISend;

  @override
  Widget build(BuildContext context) {
    final elem = message.cardElem;
    final nickname = (elem?.nickname ?? '').trim();
    final userID = (elem?.userID ?? '').trim();
    final displayName = nickname.isNotEmpty ? nickname : userID;

    return Container(
      width: 220.w,
      decoration: BoxDecoration(
        color: Styles.c_FFFFFF,
        borderRadius: borderRadius(isISend),
        border: Border.all(color: Styles.c_E8EAEF, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 10.h),
            child: Row(
              children: [
                AvatarView(
                  url: elem?.faceURL,
                  text: displayName,
                  width: 42.w,
                  height: 42.h,
                ),
                10.horizontalSpace,
                Expanded(
                  child: Text(
                    displayName.isNotEmpty ? displayName : StrRes.carte,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.ts_0C1C33_17sp,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 0.5,
            thickness: 0.5,
            color: Styles.c_E8EAEF,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            child: Text(
              StrRes.carte,
              style: Styles.ts_8E9AB0_12sp,
            ),
          ),
        ],
      ),
    );
  }
}
