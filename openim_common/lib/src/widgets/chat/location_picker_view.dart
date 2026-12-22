import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:openim_common/openim_common.dart';

class LocationPickerResult {
  const LocationPickerResult({
    required this.latitude,
    required this.longitude,
    required this.description,
  });

  final double latitude;
  final double longitude;
  final String description;
}

class LocationPickerView extends StatefulWidget {
  const LocationPickerView({super.key});

  @override
  State<LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<LocationPickerView> {
  final MapController _mapController = MapController();
  final TextEditingController _nameController = TextEditingController();

  LatLng _selectedPoint = const LatLng(39.9042, 116.4074);
  bool _locating = true;

  @override
  void initState() {
    super.initState();
    _locateCurrentPosition();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _locateCurrentPosition() async {
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        IMViews.showToast('Please enable location services');
        if (mounted) setState(() => _locating = false);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        IMViews.showToast('Location permission denied');
        if (mounted) setState(() => _locating = false);
        return;
      }

      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      final lastKnown = await Geolocator.getLastKnownPosition(
        forceAndroidLocationManager: isAndroid,
      );
      if (lastKnown != null && mounted) {
        final point = LatLng(lastKnown.latitude, lastKnown.longitude);
        setState(() => _selectedPoint = point);
        _mapController.move(point, 16.0);
      }

      Position? pos;
      try {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: isAndroid
              ? AndroidSettings(
                  accuracy: LocationAccuracy.medium,
                  forceLocationManager: true,
                  timeLimit: const Duration(seconds: 10),
                )
              : const LocationSettings(
                  accuracy: LocationAccuracy.medium,
                  timeLimit: Duration(seconds: 10),
                ),
        );
      } catch (_) {
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 8),
          ),
        );
      }

      if (!mounted) return;
      final point = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _selectedPoint = point;
        _locating = false;
      });
      _mapController.move(point, 16.0);
    } catch (e) {
      Logger.print('locateCurrentPosition error: $e');
      if (mounted) {
        setState(() => _locating = false);
        IMViews.showToast('Failed to get current location');
      }
    }
  }

  void _confirmSelection() {
    final name = _nameController.text.trim();
    final coords =
        '${_selectedPoint.latitude.toStringAsFixed(5)}, ${_selectedPoint.longitude.toStringAsFixed(5)}';
    final description = json.encode({
      'name': name.isNotEmpty ? name : StrRes.location,
      'addr': coords,
    });
    Get.back(
      result: LocationPickerResult(
        latitude: _selectedPoint.latitude,
        longitude: _selectedPoint.longitude,
        description: description,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coords =
        '${_selectedPoint.latitude.toStringAsFixed(5)}, ${_selectedPoint.longitude.toStringAsFixed(5)}';

    return Scaffold(
      appBar: TitleBar.back(
        title: StrRes.toolboxLocation,
        right: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _confirmSelection,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Styles.c_0089FF,
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Text(
              StrRes.send,
              style: Styles.ts_FFFFFF_14sp,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedPoint,
                    initialZoom: 15.0,
                    maxZoom: 18.0,
                    onTap: (_, point) {
                      setState(() => _selectedPoint = point);
                    },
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
                          point: _selectedPoint,
                          child: Icon(
                            Icons.location_on_sharp,
                            color: Styles.c_FF381F,
                            size: 34,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 16.w,
                  bottom: 16.h,
                  child: FloatingActionButton.small(
                    heroTag: 'locate_me',
                    backgroundColor: Styles.c_FFFFFF,
                    onPressed: _locateCurrentPosition,
                    child: _locating
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.my_location,
                            color: Styles.c_0C1C33,
                            size: 20.w,
                          ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            color: Styles.c_FFFFFF,
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: StrRes.location,
                      hintStyle: Styles.ts_8E9AB0_14sp,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6.r),
                        borderSide: BorderSide(color: Styles.c_E8EAEF),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6.r),
                        borderSide: BorderSide(color: Styles.c_E8EAEF),
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  Text(
                    coords,
                    style: Styles.ts_8E9AB0_12sp,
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
