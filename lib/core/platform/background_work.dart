import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How much is going on that needs the network, also while another app covers
/// this one. Android closes the connections of an app a few seconds after it
/// has left the screen, unless a service runs. The system's file picker is
/// enough to cause it.
class BackgroundWork extends Notifier<int> {
  @override
  int build() => 0;

  Future<T> during<T>(Future<T> Function() work) async {
    state++;
    try {
      return await work();
    } finally {
      if (ref.mounted) state--;
    }
  }
}

final backgroundWorkProvider = NotifierProvider<BackgroundWork, int>(
  BackgroundWork.new,
);
