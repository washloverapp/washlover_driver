import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

class PageNotifier extends StateNotifier<PageController> {
  PageNotifier() : super(PageController(initialPage: 0));

  Future<void> getPage() async {
    state = PageController(initialPage: 0);
  }

  Future<void> changePage(int size) async {
    state.animateToPage(size, duration: Duration(milliseconds: 500), curve: Curves.ease);
  }
}

final pageController = StateNotifierProvider<PageNotifier, PageController>((ref) {
  final notifier = PageNotifier();
  // notifier.getPage();
  return notifier;
});

class bottomSelectedNotifier extends StateNotifier<int> {
  bottomSelectedNotifier() : super(0);

  Future<void> getIndex() async {
    state = 0;
  }

  Future<void> changeIndex(int size) async {
    state = size;
  }
}

final menuSelectedIndex = StateNotifierProvider<bottomSelectedNotifier, int>((ref) {
  final notifier = bottomSelectedNotifier();
  notifier.getIndex();
  return notifier;
});

final isStickyOnTopProvider = StateProvider<bool>((ref) => true);
final onTapMenu = StateProvider<bool>((ref) => false);
final slideTopProvider = StateProvider<bool>((ref) => true);
