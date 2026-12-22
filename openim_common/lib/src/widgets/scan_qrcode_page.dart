import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:openim_common/openim_common.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class ScanQrcodePage extends StatefulWidget {
  const ScanQrcodePage({super.key});

  @override
  State<ScanQrcodePage> createState() => _ScanQrcodePageState();
}

class _ScanQrcodePageState extends State<ScanQrcodePage> {
  final GlobalKey _qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? _controller;
  StreamSubscription<Barcode>? _scanSub;
  bool _handled = false;
  bool _flashOn = false;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      _controller?.pauseCamera();
    }
    _controller?.resumeCamera();
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    _controller = controller;
    _scanSub = controller.scannedDataStream.listen((scanData) async {
      final code = scanData.code?.trim();
      if (code == null || code.isEmpty || _handled) return;
      _handled = true;
      await _handleCode(code);
    });
  }

  Future<void> _handleCode(String code) async {
    if (code.startsWith(Config.groupScheme)) {
      final groupID = code.substring(Config.groupScheme.length).trim();
      if (groupID.isNotEmpty) {
        await _controller?.pauseCamera();
        PackageBridge.scanBridge?.scanOutGroupID(groupID);
        return;
      }
    } else if (code.startsWith(Config.friendScheme)) {
      final userID = code.substring(Config.friendScheme.length).trim();
      if (userID.isNotEmpty) {
        await _controller?.pauseCamera();
        PackageBridge.scanBridge?.scanOutUserID(userID);
        return;
      }
    }
    IMViews.showToast(code);
    await Future.delayed(const Duration(seconds: 2));
    _handled = false;
  }

  Future<void> _toggleFlash() async {
    await _controller?.toggleFlash();
    final status = await _controller?.getFlashStatus() ?? false;
    if (mounted) {
      setState(() {
        _flashOn = status;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          QRView(
            key: _qrKey,
            onQRViewCreated: _onQRViewCreated,
            overlay: QrScannerOverlayShape(
              borderColor: Styles.c_0089FF,
              borderRadius: 8,
              borderLength: 28,
              borderWidth: 4,
              cutOutSize: 240.w,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Get.back(),
                  ),
                  Expanded(
                    child: Text(
                      StrRes.scan,
                      textAlign: TextAlign.center,
                      style: Styles.ts_FFFFFF_18sp_medium,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 72.h,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  StrRes.scanHint,
                  style: Styles.ts_FFFFFF_14sp,
                ),
                20.verticalSpace,
                IconButton(
                  iconSize: 32,
                  color: _flashOn ? Styles.c_0089FF : Colors.white,
                  icon: Icon(_flashOn ? Icons.flashlight_on : Icons.flashlight_off),
                  onPressed: _toggleFlash,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
