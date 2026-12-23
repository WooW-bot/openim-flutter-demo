import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_openim_sdk_rust/flutter_openim_sdk_rust.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:openim_common/openim_common.dart';

(String, String) parseLocationDescription(
  String? raw,
  double? latitude,
  double? longitude,
) {
  final coords = (latitude != null && longitude != null)
      ? '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}'
      : '';
  if (raw != null && raw.trim().isNotEmpty) {
    try {
      final decoded = json.decode(raw);
      if (decoded is Map) {
        final name = (decoded['name'] ?? '').toString().trim();
        final addr = (decoded['addr'] ?? '').toString().trim();
        if (name.isNotEmpty || addr.isNotEmpty) {
          return (
            name.isNotEmpty ? name : StrRes.location,
            addr.isNotEmpty ? addr : coords,
          );
        }
      }
    } catch (_) {}
    return (raw.trim(), coords);
  }
  return (StrRes.location, coords);
}

class ChatLocationView extends StatelessWidget {
  const ChatLocationView({
    super.key,
    required this.message,
    required this.isISend,
  });

  final Message message;
  final bool isISend;

  @override
  Widget build(BuildContext context) {
    final elem = message.locationElem;
    final lat = elem?.latitude ?? 0.0;
    final lng = elem?.longitude ?? 0.0;
    final (title, subtitle) =
        parseLocationDescription(elem?.description, lat, lng);

    return Container(
      width: 220.w,
      clipBehavior: Clip.antiAlias,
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
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Styles.ts_0C1C33_14sp,
                ),
                if (subtitle.isNotEmpty) ...[
                  3.verticalSpace,
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Styles.ts_8E9AB0_12sp,
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 220.w,
            height: 96.h,
            child: IgnorePointer(
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(lat, lng),
                  initialZoom: 15.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.none,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://webrd01.is.autonavi.com/appmaptile?lang=zh_cn&size=1&scale=1&style=8&x={x}&y={y}&z={z}',
                    userAgentPackageName: 'io.openim.flutter.demo',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(lat, lng),
                        child: Icon(
                          Icons.location_on_sharp,
                          color: Styles.c_FF381F,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
