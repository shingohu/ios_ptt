import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

///默认channelUUID
final String PTChannelUUID = "10000000-1000-1000-1000-100000000000";

class PTInstantiationError extends Error {
  final PTInstantiationErrorCode code;

  PTInstantiationError(this.code);

  @override
  String toString() {
    return "PTInstantiationError:${code.name}";
  }
}

enum PTInstantiationErrorCode {
  unknown,
  invalidPlatform,
  missingBackgroundMode,
  missingPushServerEnvironment,
  missingEntitlement,
  instantiationAlreadyInProgress,
}

enum PTServiceStatus { ready, connecting, unavailable }

enum PTTransmissionMode { fullDuplex, halfDuplex, listenOnly }

enum PTChannelJoinReason { developerRequest, channelRestoration }

enum PTChannelLeaveReason { unknown, userRequest, developerRequest, systemPolicy }

enum PTChannelTransmitRequestSource { unknown, userRequest, developerRequest, handsfreeButton }

enum PTChannelError {
  unknown,
  appNotForeground,
  channelNotFound,
  channelLimitReached,
  callActive,
  transmissionInProgress,
  transmissionNotFound,
  deviceManagementRestriction,
  screenTimeRestriction,
  transmissionNotAllowed,
}

final _methodChannel = MethodChannel('ios_ptt');

///iOS PushToTalk manager
class PTChannelManager {
  String? _activeChannelUUID;

  ///当前活动的UUID
  String? get activeUUID => _activeChannelUUID;

  _SimpleLock _lock = _SimpleLock();
  PTChannelManagerDelegate? _delegate;

  PTChannelManager._() {
    if (Platform.isIOS) {
      _methodChannel.setMethodCallHandler((call) async {
        String method = call.method;
        dynamic arguments = call.arguments;
        dynamic realArg;
        if (method == "didJoinChannel") {
          realArg = PTChannelJoinReason.values.elementAt(arguments);
          _delegate?.didJoinChannel(realArg);
        } else if (method == "didLeaveChannel") {
          realArg = PTChannelLeaveReason.values.elementAt(arguments);
          _delegate?.didLeaveChannel(realArg);
        } else if (method == "failedToJoinChannel") {
          realArg = PTChannelError.values.elementAt(arguments);
          _delegate?.failedToJoinChannel(realArg);
        } else if (method == "failedToLeaveChannel") {
          realArg = PTChannelError.values.elementAt(arguments);
          _delegate?.failedToLeaveChannel(realArg);
        } else if (method == "failedToStopTransmitting") {
          realArg = PTChannelError.values.elementAt(arguments);
          _delegate?.failedToStopTransmittingInChannel(realArg);
        } else if (method == "failedToBeginTransmitting") {
          realArg = PTChannelError.values.elementAt(arguments);
          _delegate?.failedToBeginTransmittingInChannel(realArg);
        } else if (method == "didBeginTransmitting") {
          realArg = PTChannelTransmitRequestSource.values.elementAt(arguments);
          _delegate?.didBeginTransmitting(realArg);
        } else if (method == "didEndTransmitting") {
          realArg = PTChannelTransmitRequestSource.values.elementAt(arguments);
          _delegate?.didEndTransmitting(realArg);
        } else if (method == "didActivate") {
          _delegate?.didActivate();
        } else if (method == "didDeactivate") {
          _delegate?.didDeactivate();
        } else if (method == "receivedEphemeralPushToken") {
          _delegate?.receivedEphemeralPushToken(arguments);
        }
        await activeChannelUUID;
        if (realArg != null && realArg is Enum) {
          print("PTChannelManager: $method ${realArg.name}");
        } else if (arguments != null) {
          print("PTChannelManager: $method $arguments");
        } else {
          print("PTChannelManager: $method");
        }
      });
    }
  }

  ///create channelManager  may throw error
  static Future<PTChannelManager?> channelManager(PTChannelManagerDelegate delegate) async {
    if (Platform.isIOS) {
      int? error = await _methodChannel.invokeMethod<int?>("create");
      if (error != null) {
        throw PTInstantiationError(PTInstantiationErrorCode.values.elementAt(error));
      } else {
        PTChannelManager manager = PTChannelManager._();
        await manager.activeChannelUUID;
        manager._delegate = delegate;
        return manager;
      }
    }
    return null;
  }

  ///request join channel
  Future<void> requestJoinChannel(String channelUUID, String name, {Uint8List? image}) async {
    if (Platform.isIOS) {
      await _invokeMethod("requestJoinChannel", {"uuid": channelUUID, "name": name, "image": image});
    }
  }

  ///leave channel
  Future<void> leaveChannel(String channelUUID) async {
    if (Platform.isIOS) {
      await _invokeMethod("leaveChannel", {"uuid": channelUUID});
    }
  }

  ///request begin transmitting
  Future<void> requestBeginTransmitting(String channelUUID) async {
    if (Platform.isIOS) {
      await _invokeMethod("requestBeginTransmitting", {"uuid": channelUUID});
    }
  }

  ///stop transmitting
  Future<void> stopTransmitting(String channelUUID) async {
    if (Platform.isIOS) {
      await _invokeMethod("stopTransmitting", {"uuid": channelUUID});
    }
  }

  ///active channel UUID
  Future<String?> get activeChannelUUID async {
    if (Platform.isIOS) {
      _activeChannelUUID = await _invokeMethod("activeChannelUUID") as String?;
      return activeUUID;
    }
    return null;
  }

  ///update channel descriptor
  Future<void> setChannelDescriptor(String channelUUID, String name, {Uint8List? image}) async {
    if (Platform.isIOS) {
      await _invokeMethod("setChannelDescriptor", {"uuid": channelUUID, "name": name, "image": image});
    }
  }

  ///set service status
  Future<void> setServiceStatus(String channelUUID, PTServiceStatus status) async {
    if (Platform.isIOS) {
      await _invokeMethod("setServiceStatus", {"uuid": channelUUID, "status": status.index});
    }
  }

  ///set transmissio  mode
  Future<void> setTransmissionMode(String channelUUID, PTTransmissionMode mode) async {
    if (Platform.isIOS) {
      await _invokeMethod("setTransmissionMode", {"uuid": channelUUID, "mode": mode.index});
    }
  }

  ///set active remote participant
  Future<void> setActiveRemoteParticipant(String channelUUID, String name, {Uint8List? image}) async {
    if (Platform.isIOS) {
      await _invokeMethod("setActiveRemoteParticipant", {"uuid": channelUUID, "name": name, "image": image});
    }
  }

  ///set deactive remote participant
  Future<void> setDeactiveRemoteParticipant(String channelUUID) async {
    if (Platform.isIOS) {
      await _invokeMethod("setActiveRemoteParticipant", {"uuid": channelUUID});
    }
  }

  ///dispose
  void dispose() {
    if (Platform.isIOS) {
      _invokeMethod("destroy");
      this._delegate = null;
      this._activeChannelUUID = null;
    }
  }

  Future<T?> _invokeMethod<T>(String method, [dynamic arguments]) async {
    return _lock.synchronized(() async {
      return await _methodChannel.invokeMethod<T>(method, arguments);
    });
  }
}

abstract mixin class PTChannelManagerDelegate {
  void didJoinChannel(PTChannelJoinReason reason) {}

  void didLeaveChannel(PTChannelLeaveReason reason) {}

  void didBeginTransmitting(PTChannelTransmitRequestSource source) {}

  void didEndTransmitting(PTChannelTransmitRequestSource source) {}

  void receivedEphemeralPushToken(Uint8List pushToken) {}

  void didActivate() {}

  void didDeactivate() {}

  void failedToJoinChannel(PTChannelError error) {}

  void failedToLeaveChannel(PTChannelError error) {}

  void failedToBeginTransmittingInChannel(PTChannelError error) {}

  void failedToStopTransmittingInChannel(PTChannelError error) {}
}

class _SimpleLock {
  // 标记当前锁是否被占用
  bool _locked = false;

  // 等待获取锁的任务队列（存储 Completer 用于唤醒等待的任务）
  final List<Completer<void>> _waitingQueue = [];

  /// 获取锁（阻塞直到获取到锁）
  Future<void> lock() async {
    // 如果锁未被占用，直接获取锁
    if (!_locked) {
      _locked = true;
      return;
    }

    // 如果锁已被占用，创建 Completer 并加入等待队列，等待被唤醒
    final completer = Completer<void>();
    _waitingQueue.add(completer);
    await completer.future;
  }

  /// 释放锁（唤醒等待队列中的下一个任务）
  void unlock() {
    // 如果没有等待的任务，直接释放锁
    if (_waitingQueue.isEmpty) {
      _locked = false;
      return;
    }

    // 唤醒等待队列中的第一个任务
    final nextCompleter = _waitingQueue.removeAt(0);
    nextCompleter.complete();
  }

  /// 同步执行代码块（核心方法，自动加锁/解锁）
  Future<T> synchronized<T>(FutureOr<T> Function() callback) async {
    // 1. 获取锁（阻塞直到拿到锁）
    await lock();
    try {
      // 2. 执行临界区代码
      return await callback();
    } finally {
      // 3. 无论代码执行成功/失败，都要释放锁（避免死锁）
      unlock();
    }
  }
}
