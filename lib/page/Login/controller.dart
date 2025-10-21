import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/legacy.dart';

class PageNotifier extends StateNotifier<int> {
  PageNotifier() : super(0); // Initial page index is 0

  void setPage(int index) {
    state = index;
  }
}

// Create the StateNotifierProvider
final pageProvider = StateNotifierProvider<PageNotifier, int>((ref) {
  return PageNotifier();
});