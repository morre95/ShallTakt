import 'package:flutter/widgets.dart';

extension CloseRoute on BuildContext {
  /// Closes the page or sheet this belongs to, if it is still the one on top.
  ///
  /// For work that takes time. The user may have left meanwhile, and a plain
  /// pop would then close whatever they went to, or the last page of the app.
  void closeRoute<T>([T? result]) {
    if (mounted && (ModalRoute.isCurrentOf(this) ?? false)) {
      Navigator.pop(this, result);
    }
  }
}
