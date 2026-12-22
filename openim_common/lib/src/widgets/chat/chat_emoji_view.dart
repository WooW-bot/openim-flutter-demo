import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:openim_common/openim_common.dart';

class ChatEmojiView extends StatelessWidget {
  const ChatEmojiView({
    super.key,
    this.controller,
  });

  final TextEditingController? controller;

  static const List<String> _emojis = [
    '😀', '😁', '😂', '🤣', '😃', '😄', '😅', '😆',
    '😉', '😊', '😋', '😎', '😍', '😘', '🥰', '😗',
    '😙', '😚', '🙂', '🤗', '🤩', '🤔', '🤨', '😐',
    '😑', '😶', '🙄', '😏', '😣', '😥', '😮', '🤐',
    '😯', '😪', '😫', '😴', '😌', '😛', '😜', '😝',
    '🤤', '😒', '😓', '😔', '😕', '🙃', '🤑', '😲',
    '🙁', '😖', '😞', '😟', '😤', '😢', '😭', '😦',
    '😧', '😨', '😩', '🤯', '😬', '😰', '😱', '🥵',
    '🥶', '😳', '🤪', '😵', '😡', '😠', '🤬', '😷',
    '🤒', '🤕', '🤢', '🤮', '🤧', '😇', '🤠', '🥳',
    '🥺', '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤',
    '💔', '👍', '👎', '👏', '🙌', '🤝', '🙏', '✌️',
    '🤞', '👌', '💪', '🎉', '🔥', '✨', '💯', '🚀',
  ];

  void _insertEmoji(String emoji) {
    final ctrl = controller;
    if (ctrl == null) return;
    final text = ctrl.text;
    final sel = ctrl.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final newText = text.replaceRange(start, end, emoji);
    ctrl.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
  }

  void _deleteLast() {
    final ctrl = controller;
    if (ctrl == null || ctrl.text.isEmpty) return;
    final text = ctrl.text;
    final sel = ctrl.selection;
    final cursor = sel.isValid ? sel.start : text.length;
    if (sel.isValid && !sel.isCollapsed) {
      final newText = text.replaceRange(sel.start, sel.end, '');
      ctrl.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: sel.start),
      );
      return;
    }
    if (cursor <= 0) return;
    final before = text.substring(0, cursor);
    final after = text.substring(cursor);
    final trimmedBefore = before.characters.skipLast(1).toString();
    ctrl.value = TextEditingValue(
      text: '$trimmedBefore$after',
      selection: TextSelection.collapsed(offset: trimmedBefore.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Styles.c_F0F2F6,
      height: 224.h,
      child: Stack(
        children: [
          GridView.builder(
            padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 48.h),
            itemCount: _emojis.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              mainAxisSpacing: 6.h,
              crossAxisSpacing: 6.w,
            ),
            itemBuilder: (_, index) {
              final emoji = _emojis[index];
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _insertEmoji(emoji),
                child: Center(
                  child: Text(
                    emoji,
                    style: TextStyle(fontSize: 24.sp),
                  ),
                ),
              );
            },
          ),
          Positioned(
            right: 12.w,
            bottom: 8.h,
            child: Material(
              color: Styles.c_FFFFFF,
              borderRadius: BorderRadius.circular(6.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(6.r),
                onTap: _deleteLast,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                  child: Icon(
                    Icons.backspace_outlined,
                    size: 20.sp,
                    color: Styles.c_0C1C33,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
