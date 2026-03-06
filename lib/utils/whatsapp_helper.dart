import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../constant.dart';

class WhatsAppHelper {
  static Future<void> shareToWhatsApp({
    required Uint8List? frontImage,
    required Uint8List? backImage,
  }) async {
    try {
      // Format WhatsApp number
      final cleanNumber = whatsappNumber.replaceAll(RegExp(r'[\s+]'), '');

      if (Platform.isAndroid) {
        await _shareToWhatsAppAndroid(frontImage, backImage, cleanNumber);
      } else if (Platform.isIOS) {
        await _shareToWhatsAppIOS(frontImage, backImage, cleanNumber);
      } else {
        await _openWhatsAppChat(cleanNumber);
      }
    } catch (e) {
      print("Error sharing to WhatsApp: $e");
      // Fallback: just open WhatsApp chat
      final cleanNumber = whatsappNumber.replaceAll(RegExp(r'[\s+]'), '');
      await _openWhatsAppChat(cleanNumber);
    }
  }

  static Future<void> _shareToWhatsAppAndroid(
      Uint8List? frontImage,
      Uint8List? backImage,
      String phoneNumber,
      ) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final List<XFile> filesToShare = [];

      if (frontImage != null) {
        final file = File('${tempDir.path}/front_design.png');
        await file.writeAsBytes(frontImage);
        filesToShare.add(XFile(file.path));
      }

      if (backImage != null) {
        final file = File('${tempDir.path}/back_design.png');
        await file.writeAsBytes(backImage);
        filesToShare.add(XFile(file.path));
      }

      // 🔹 No images → just open WhatsApp chat
      if (filesToShare.isEmpty) {
        await _openWhatsAppChat(phoneNumber);
        return;
      }

      // 🔹 Step 1: Open WhatsApp chat
      await _openWhatsAppChat(phoneNumber);

      // 🔹 Step 2: Small delay so WhatsApp is ready
      await Future.delayed(const Duration(milliseconds: 800));

      // 🔹 Step 3: Share images
      await Share.shareXFiles(
        filesToShare,
        text: 'Custom design images',
      );

      // 🔹 Cleanup temp files
      Future.delayed(const Duration(seconds: 5), () async {
        for (final file in filesToShare) {
          try {
            final f = File(file.path);
            if (await f.exists()) {
              await f.delete();
            }
          } catch (_) {}
        }
      });
    } catch (e) {
      print('WhatsApp Android share failed: $e');
      await _openWhatsAppChat(phoneNumber);
    }
  }

  static Future<void> _shareToWhatsAppIOS(
      Uint8List? frontImage, Uint8List? backImage, String phoneNumber) async {
    try {
      await _openWhatsAppChat(phoneNumber);
      if (frontImage != null || backImage != null) {
        await Future.delayed(const Duration(milliseconds: 500));
        
        final tempDir = await getTemporaryDirectory();
        final List<XFile> filesToShare = [];

        if (frontImage != null) {
          final frontFile = File('${tempDir.path}/front_design.png');
          await frontFile.writeAsBytes(frontImage);
          filesToShare.add(XFile(frontFile.path));
        }
        if (backImage != null) {
          final backFile = File('${tempDir.path}/back_design.png');
          await backFile.writeAsBytes(backImage);
          filesToShare.add(XFile(backFile.path));
        }

        if (filesToShare.isNotEmpty) {
          await Share.shareXFiles(filesToShare, text: 'Custom design images');
        }

        // Clean up
        Future.delayed(const Duration(seconds: 5), () async {
          for (var file in filesToShare) {
            try {
              if (await File(file.path).exists()) {
                await File(file.path).delete();
              }
            } catch (e) {
              print("Error deleting temp file: $e");
            }
          }
        });
      }
    } catch (e) {
      print("Error sharing to WhatsApp iOS: $e");
    }
  }

  static Future<void> _openWhatsAppChat(String phoneNumber) async {
    try {
      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      final Uri uri = Platform.isAndroid || Platform.isIOS
          ? Uri.parse('whatsapp://send?phone=$cleanNumber')
          : Uri.parse('https://wa.me/$cleanNumber');

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        final webUri = Uri.parse('https://wa.me/$cleanNumber');
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print('Failed to open WhatsApp: $e');
      Get.snackbar(
        'WhatsApp',
        'Please contact: $phoneNumber',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}




