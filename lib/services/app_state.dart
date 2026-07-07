import 'package:flutter/foundation.dart';

class AppState {
  static ValueNotifier<int> refresh = ValueNotifier<int>(0);

  static void notify() {
    refresh.value++;
  }
}