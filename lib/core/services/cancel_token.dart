import 'package:flutter/foundation.dart';

/// A token that can be used to signal the cancellation of an asynchronous operation.
class CancelToken {
  bool _isCancelled = false;

  /// Whether the operation has been cancelled.
  bool get isCancelled => _isCancelled;

  VoidCallback? _onCancel;

  /// Sets a callback that will be called when [cancel] is invoked.
  set onCancel(VoidCallback callback) {
    if (_isCancelled) {
      callback();
    } else {
      _onCancel = callback;
    }
  }

  /// Signals that the operation should be cancelled.
  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    _onCancel?.call();
    _onCancel = null;
  }
}

/// Thrown when an operation is cancelled.
class OperationCancelledException implements Exception {
  final String message;
  OperationCancelledException([this.message = 'Operation was cancelled']);

  @override
  String toString() => 'OperationCancelledException: $message';
}
