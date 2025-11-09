import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:washlover_driver/service/apiUrl.dart';
import 'package:washlover_driver/service/local_storage.dart';

final onTapMenu = StateProvider<bool>((ref) => false);
final slideTopProvider = StateProvider<bool>((ref) => true);

class Message {
  final String id;
  final String text;
  final String senderId; // ID ของผู้ส่ง (เช่น 'user123' คือตัวเรา)
  final DateTime timestamp;

  Message({required this.id, required this.text, required this.senderId, required this.timestamp});

  // Property ที่ช่วยตรวจสอบว่าเป็นข้อความของเราเองหรือไม่
  bool get isSentByMe => senderId == 'user123';
}

class GetListMessenger extends StateNotifier<List<Message>> {
  GetListMessenger(this.ref) : super([]) {
    build();
  }

  final Ref ref;

  void build() {
    var x = [
      Message(
        id: '1',
        text: 'สวัสดีครับ เป็นยังไงบ้าง?',
        senderId: 'user456',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      Message(
        id: '2',
        text: 'สบายดีครับ! คุณล่ะ?',
        senderId: 'user123',
        timestamp: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
    ];

    state = x;
  }

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      senderId: 'user123', // Assume current user is 'user123'
      timestamp: DateTime.now(),
    );

    // Update state immutably
    state = [...state, newMessage];
  }
}

final chatListProvider = StateNotifierProvider<GetListMessenger, List<Message>>((ref) {
  return GetListMessenger(ref);
});
