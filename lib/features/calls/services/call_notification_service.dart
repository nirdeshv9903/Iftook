import 'dart:convert';
import 'dart:async';
import 'dart:io' show Platform; // Import Platform
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:iftook/features/calls/controllers/call_controller.dart';
import 'package:iftook/features/calls/presentation/screens/dedicatedScreens/instaTalk/ITVideoCall.dart';
import 'package:iftook/features/calls/presentation/screens/dedicatedScreens/instaTalk/ITVoiceCall.dart';
import 'package:iftook/features/calls/presentation/screens/dedicatedScreens/meetingCalls/normalVideoCall.dart';
import 'package:iftook/features/calls/presentation/screens/dedicatedScreens/meetingCalls/normalVoiceCall.dart';
import 'package:iftook/features/calls/presentation/screens/loading_voice_call_screen.dart';
// import 'package:iftook/features/calls/presentation/screens/missed_call_screen.dart';
import 'package:iftook/features/calls/presentation/screens/video_call_screen.dart';
import 'package:iftook/features/calls/services/ringtone_service.dart'; // Import the new service
import 'package:iftook/features/profile/data/models/user.dart';
import 'package:iftook/core/services/api_service.dart';
import 'package:permission_handler/permission_handler.dart';

/// CallNotificationService handles incoming call notifications using CallKit.
///
/// This service manages the full lifecycle of a call notification:
/// 1. Receiving call data from Firebase
/// 2. Displaying CallKit UI to the user
/// 3. Handling user actions (accept, decline, miss)
/// 4. Transitioning to the appropriate call screen
/// 5. Managing call state through CallController
class CallNotificationService {
  static final CallNotificationService _instance =
      CallNotificationService._internal();
  factory CallNotificationService() => _instance;
  // In the constructor or initialization:
  CallNotificationService._internal() {
    _ringtoneService = RingtoneService();
    _ringtoneService.initialize();

    // Initialize CallController if not already present
    if (!Get.isRegistered<CallController>()) {
      Get.put<CallController>(CallController(), permanent: true);
    }
  }

  // State tracking variables
  bool _isHandlingCall =
      false; // Tracks if service is actively processing a call setup
  String?
      _currentCallId; // Stores the ID of the call currently being managed by CallKit
  StreamSubscription? _callEventSubscription;
  final Set<String> _callsBeingEnded = {}; // To prevent re-entrant call ending

  // Call ringtone control - now using the dedicated service
  late final RingtoneService _ringtoneService;

  // Call Controller reference for state management
  CallController? _callController;

  // Local notifications for fallback
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Get the call controller instance
  CallController get callController {
    if (_callController == null) {
      try {
        _callController = Get.find<CallController>();
      } catch (e) {
        _callController = Get.put(CallController());
      }
    }
    return _callController!;
  }

  /// Handles an incoming call push notification
  ///
  /// Displays the CallKit UI and sets up event handlers
  Future<void> handleIncomingCall(RemoteMessage message) async {
    final data = message.data.entries;
    debugPrint("🔍 Incoming FCM message: $data");

    debugPrint('🔔 Processing incoming call notification');
    debugPrint('🔔 Incoming call data: ${message.data}');
    debugPrint('🔔 Notification title: ${message.notification?.title}');
    debugPrint('🔔 Notification body: ${message.notification?.body}');

    // Check if we're already handling a call
    if (_isHandlingCall) {
      debugPrint('⚠️ Already handling a call, ignoring new call');
      return;
    }

    try {
      // Request permissions first to ensure we can show the CallKit UI
      await _requestPermissions();

      // Check if we are already displaying a CallKit notification for a different call
      if (_isHandlingCall &&
          _currentCallId != null &&
          _currentCallId != message.data['meetingId']) {
        debugPrint(
            '⚠️ CallKit UI is active for $_currentCallId. New call ${message.data['meetingId']} ignored.');
        return;
      }

      _isHandlingCall = true; // Mark that we are starting to handle/show a call

      // Get the meeting ID and validate it
      final newCallId = message.data['meetingId']?.toString();
      if (newCallId == null || newCallId.isEmpty) {
        debugPrint(
            '❌ Error: meetingId is null or empty in incoming call data.');
        _isHandlingCall = false;
        return;
      }
      _currentCallId =
          newCallId; // Set the ID for the call we are about to show

      // Update the CallController's state to incoming
      callController.updateCallState(CallState.incoming);

      final callChannel = message.data['channelName'] ?? '';
      final callToken = message.data['token'] ?? '';
      final isFriend = parseBool(message.data['isFriend']) ?? false;
      final isVideo = parseBool(message.data['isVideo']) ?? false;
      final callerName = message.data['callerName'] ?? '';
      final sId = message.data['id'] ?? '';
      final dateTime = DateTime.now();
      final type = message.data['meetingType'] ?? 'regularMeeting';

      debugPrint("📞 Incoming Call Details:");
      debugPrint("🔹 Channel: $callChannel");
      debugPrint("🔹 Token: $callToken");
      debugPrint("🔹 Is Friend: $isFriend");
      debugPrint("🔹 Is Video: $isVideo");
      debugPrint("🔹 Caller Name: $callerName");
      debugPrint("🔹 Session ID: $sId");
      debugPrint("🔹 Time: $dateTime");
      debugPrint("🔹 Meeting Type: $type");

      callController.setupIncomingCall(
          callId: newCallId,
          callChannel: callChannel,
          callToken: callToken,
          isFriend: isFriend,
          isVideo: isVideo,
          name: callerName,
          scheduledtime: dateTime,
          sid: sId,
          type: type);

      debugPrint('📞 Current call ID set to: $_currentCallId');

      // Extract call data

      final String meetingType =
          message.data['meetingType'] ?? 'regularMeeting';
      final bool isInstatalk = message.data['isInstatalk'] == 'true';
      final String callDuration =
          message.data['duration'] ?? message.data['duration'] ?? "30";
      final String callerImage = message.data['callerImage'] ??
          message.data['callerProfilePicture'] ??
          message.data['senderImage'] ??
          "";
      final String callerId =
          message.data['callerId'] ?? message.data['senderId'] ?? "";
      final String channelName = message.data['channelName'] ?? "";
      final String token = message.data['token'] ?? "";
      final bool isFriend2 = message.data['isFriend'] == 'true';

      debugPrint('📞 Call details:');
      debugPrint('- Caller: $callerName');
      debugPrint('- Type: $type');
      debugPrint('- Channel: $channelName');
      debugPrint('- Token: $token');
      debugPrint('- Duration: $callDuration');

      // Cancel any existing call notifications first
      await FlutterCallkitIncoming.endAllCalls();
      debugPrint('✅ Ended any existing calls');

      // Create call parameters with improved lock screen handling
      final params = CallKitParams(
        id: _currentCallId!,
        nameCaller: callerName,
        appName: 'iftook',
        avatar: callerImage,
        handle: callerId,
        type: isVideo ? 1 : 0,
        // Fix decimal duration parsing by converting to integer milliseconds
        duration: ((double.tryParse(callDuration) ?? 30.0) * 1000).toInt(),
        textAccept: 'Accept',
        textDecline: 'Decline',
        missedCallNotification: NotificationParams(
          showNotification: false,
          isShowCallback: true,
          subtitle: 'Missed call from $callerName',
          callbackText: 'Call back',
        ),
        callingNotification: const NotificationParams(
          showNotification: true,
          isShowCallback: true,
          subtitle: 'Incoming call...',
          callbackText: 'Hang Up',
        ),
        extra: <String, dynamic>{
          'meetingId': _currentCallId,
          'channelName': channelName,
          'token': token,
          'callerId': callerId,
          'duration': callDuration,
          'callRate': message.data['callRate'] ?? "0",
          'callerRating': message.data['callerRating'] ?? "0",
          'isInstatalk': isInstatalk,
          'meetingType': meetingType,
          'isVideo': isVideo,
          'callerName': callerName,
          'callerImage': callerImage,
          'isFriend': isFriend2,
          'timestamp': DateTime.now().millisecondsSinceEpoch
        },
        headers: <String, dynamic>{
          'apiKey': 'Abc@123!',
          'platform': 'flutter',
        },
        android: const AndroidParams(
          isCustomNotification: true,
          isCustomSmallExNotification: true,
          isShowLogo: true,
          ringtonePath: 'ringtone_default', // Custom ringtone in res/raw folder
          backgroundColor: '#0955fa',
          actionColor: '#4CAF50',
          textColor: '#ffffff',
          incomingCallNotificationChannelName: "Incoming Call",
          missedCallNotificationChannelName: "Missed Call",
          isShowCallID: false,
          isShowFullLockedScreen: true, // Critical for locked screen display
          isImportant: true,
        ),
        ios: const IOSParams(
          iconName: 'CallKitLogo',
          handleType: 'generic',
          supportsVideo: true,
          maximumCallGroups: 2,
          maximumCallsPerCallGroup: 1,
          audioSessionMode: 'default',
          audioSessionActive: true,
          audioSessionPreferredSampleRate: 44100.0,
          audioSessionPreferredIOBufferDuration: 0.005,
          supportsDTMF: true,
          supportsHolding: true,
          supportsGrouping: false,
          supportsUngrouping: false,
          ringtonePath: 'system_ringtone_default',
        ),
      );

      debugPrint('📞 Showing call notification...');
      // Setup call event listeners before showing the call
      _setupCallEventListeners();

      // Play ringtone using the ringtone service
      _ringtoneService.playRingtone(asIncomingCall: true);

      // Show call notification
      await FlutterCallkitIncoming.showCallkitIncoming(params);

      // Add a fallback for locked screens - show a high priority notification
      if (Platform.isAndroid) {
        _showFullScreenNotification(
          callerName: callerName,
          isVideo: isVideo,
          meetingId: newCallId,
          callerId: callerId,
          channelName: channelName,
          token: token,
        );
      }

      debugPrint('✅ Call notification shown for $_currentCallId');
      _isHandlingCall = false; // Mark that handling/showing is complete
    } catch (e, stackTrace) {
      debugPrint('❌ Error handling incoming call: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      _resetCallState(); // Reset if error occurs during setup
    }
  }

  bool parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return false;
  }

  // Simplified method to show a full screen notification as fallback
  Future<void> _showFullScreenNotification({
    required String callerName,
    required bool isVideo,
    required String meetingId,
    required String callerId,
    required String channelName,
    required String token,
  }) async {
    try {
      debugPrint('🔔 Showing fallback notification for locked device');

      // Initialize notifications if needed
      await _initLocalNotifications();

      // Create a high priority notification with full screen intent
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'call_channel_high_priority',
        'Incoming Call High Priority',
        channelDescription: 'High priority channel for incoming calls',
        importance: Importance.max,
        priority: Priority.max,
        fullScreenIntent: true,
        ongoing: true,
        category: AndroidNotificationCategory.call,
        visibility: NotificationVisibility.public,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
      );

      // Create payload with call data
      final String payload = json.encode({
        'meetingId': meetingId,
        'callerName': callerName,
        'isVideo': isVideo,
        'channelName': channelName,
        'token': token,
        'type': isVideo ? 'video' : 'voice',
        'callerId': callerId,
      });

      // Show the notification
      // await _flutterLocalNotificationsPlugin.show(
      //   meetingId.hashCode, // Use meetingId hash as notification ID
      //   'Incoming ${isVideo ? 'Video' : 'Voice'} Call',
      //   callerName,
      //   notificationDetails,
      //   payload: payload,
      // );

      debugPrint('✅ Fallback notification shown');
    } catch (e) {
      debugPrint('❌ Error showing fallback notification: $e');
    }
  }

  // Initialize local notifications
  Future<void> _initLocalNotifications() async {
    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('notification_icon');

    // iOS initialization settings
    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Initialize settings
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification response
        try {
          if (response.payload != null) {
            final data = json.decode(response.payload!);
            // Handle the tap action based on payload
            _handleNotificationTap(data);
          }
        } catch (e) {
          debugPrint('Error handling notification tap: $e');
        }
      },
    );

    // Create notification channel for Android
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'call_channel_high_priority',
        'Incoming Call High Priority',
        description: 'High priority channel for incoming calls',
        importance: Importance.max,
      );

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  // Handle notification tap
  Future<void> _handleNotificationTap(Map<String, dynamic> data) async {
    try {
      debugPrint('👆 Handling notification tap with data: $data');

      // Validate and extract required parameters
      final meetingId = data['meetingId']?.toString() ?? '';
      final channelName = data['channelName']?.toString() ?? '';
      final token = data['token']?.toString() ?? '';
      final isVideo = data['isVideo'] == true || data['type'] == 'video';
      final callerId = data['callerId']?.toString() ?? '';
      final callerName = data['callerName']?.toString() ?? 'Unknown Caller';
      final isInstatalk = data['isInstatalk'] == true;
      final isFriend = data['isFriend'] == true;
      final duration =
          double.tryParse(data['duration']?.toString() ?? '30') ?? 30;

      // Validate required fields
      if (meetingId.isEmpty || channelName.isEmpty || token.isEmpty) {
        debugPrint('❌ Missing required call parameters in notification tap');
        return;
      }

      // Create caller user object
      final caller = User(
        sId: callerId,
        name: callerName,
        photos:
            data['callerImage'] != null ? [data['callerImage'].toString()] : [],
      );

      debugPrint('📞 Preparing to navigate to call screen for $meetingId');

      // Determine which screen to navigate to based on call type
      Widget callScreen;
      if (isInstatalk) {
        callScreen = isVideo
            ? ITVideoCallScreen(
                key: ValueKey(meetingId),
                meetingId: meetingId,
                channel: channelName,
                token: token,
                participant: caller,
                isIncomingCall: true,
              )
            : ITVoiceCallScreen(
                key: ValueKey(meetingId),
                meetingId: meetingId,
                channel: channelName,
                token: token,
                participant: caller,
                isIncomingCall: true,
                callerName: callerName,
                callerImage: data['callerImage']?.toString() ?? '',
              );
      } else {
        callScreen = isVideo
            ? NormalVideoCallScreen(
                key: ValueKey(meetingId),
                meetingId: meetingId,
                channel: channelName,
                token: token,
                participant: caller,
                initialTimer: duration,
                isIncomingCall: true,
                isFriend: isFriend,
              )
            : NormalVoiceCallScreen(
                key: ValueKey(meetingId),
                meetingId: meetingId,
                channel: channelName,
                token: token,
                participant: caller,
                isIncomingCall: true,
                callerName: callerName,
                callerImage: data['callerImage']?.toString() ?? '',
                isFriend: isFriend,
                initialTimer: duration,
              );
      }

      // Use appropriate navigation method based on app state
      if (Get.isPrepared<CallController>() && Get.context != null) {
        debugPrint('👉 Navigating to call screen (existing app instance)');
        Get.off(() => callScreen);
      } else {
        debugPrint('👉 Navigating to call screen (new app instance)');
        Get.offAll(() => callScreen);
      }

      // Update call state through controller
      final callController = Get.find<CallController>();
      callController.setupIncomingCall(
          callId: meetingId,
          callChannel: channelName,
          callToken: token,
          isFriend: isFriend,
          isVideo: isVideo,
          name: callerName,
          scheduledtime: DateTime.now(),
          sid: callerId,
          type: 'regularMeeting');
      callController.updateCallState(CallState.connecting);

      debugPrint('✅ Successfully navigated to call screen');
    } catch (e, stackTrace) {
      debugPrint('❌ Error handling notification tap: $e');
      debugPrint('❌ Stack trace: $stackTrace');

      // Show error feedback to user
      Get.snackbar(
        'Error',
        'Could not start the call',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Request necessary permissions for call functionality
  Future<void> _requestPermissions() async {
    try {
      // Request notification permissions
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: true,
        provisional: false,
        sound: true,
      );

      // Request audio permissions for calls
      await Permission.microphone.request();
      await Permission.camera.request();

      if (Platform.isAndroid) {
        // Android notification permissions
        if (await Permission.notification.isDenied) {
          await Permission.notification.request();
        }

        // For keeping device awake during call
        if (await Permission.ignoreBatteryOptimizations.isDenied) {
          await Permission.ignoreBatteryOptimizations.request();
        }

        // Request system alert window permission if needed
        if (!await Permission.systemAlertWindow.isGranted) {
          debugPrint(
              "SystemAlertWindow permission is not granted. Overlay features might not work.");
        }
      }

      debugPrint('✅ Permissions requested successfully');
    } catch (e) {
      debugPrint('❌ Error requesting permissions: $e');
    }
  }

  /// Set up CallKit event listeners
  void _setupCallEventListeners() {
    debugPrint('🎧 Setting up call event listeners');
    // Cancel any existing subscription
    _callEventSubscription?.cancel();

    // Setup new subscription
    _callEventSubscription =
        FlutterCallkitIncoming.onEvent.listen((CallEvent? event) async {
      // Ensure CallEvent is typed
      if (event == null) {
        debugPrint('⚠️ Received null event from CallKit');
        return;
      }

      final eventCallId = (event.body is Map<String, dynamic>)
          ? (event.body as Map<String, dynamic>)['id']?.toString()
          : null;
      debugPrint(
          '📞 Received CallKit event: ${event.event} for call ID: $eventCallId. Current active call ID: $_currentCallId');
      debugPrint('📞 Event body: ${event.body}');

      // Use the Event enum for comparison
      switch (event.event) {
        case Event.actionCallIncoming:
          debugPrint('📞 Incoming call event received for ID: $eventCallId.');
          // Set state to incoming
          callController.updateCallState(CallState.incoming);
          // Make sure ringtone is playing
          _ringtoneService.playRingtone(asIncomingCall: true);
          break;

        case Event.actionCallStart:
          debugPrint('📞 Outgoing call started for ID: $eventCallId.');
          callController.updateCallState(CallState.outgoing);
          break;

        // In _setupCallEventListeners method, replace the accept/decline cases:

        case Event.actionCallAccept:
          debugPrint('✅ Call accepted for ID: $eventCallId.');
          callController.updateCallState(CallState.connecting);
          await _ringtoneService.stopRingtone();

          if (eventCallId != _currentCallId && _currentCallId != null) {
            debugPrint(
                '⚠️ Accepted call ID $eventCallId does not match current ID $_currentCallId. Ignoring.');
          } else {
            // Replace _handleCallAccept with:
            callController.processIncomingCallAction('accept', {
              ...(event.body as Map<String, dynamic>? ?? {}),
              'meetingId': eventCallId,
            });
          }
          break;

        case Event.actionCallDecline:
          debugPrint('❌ Call declined for ID: $eventCallId.');
          callController.updateCallState(CallState.rejected);
          await _ringtoneService.stopRingtone();

          if (eventCallId != _currentCallId && _currentCallId != null) {
            debugPrint(
                '⚠️ Declined call ID $eventCallId does not match current ID $_currentCallId. Ignoring.');
          } else {
            // Replace _handleCallDecline with:
            callController.processIncomingCallAction('reject', {
              ...(event.body as Map<String, dynamic>? ?? {}),
              'meetingId': eventCallId,
            });
          }
          break;
        case Event.actionCallEnded:
          debugPrint('📞 Call ended event for ID: $eventCallId.');
          callController.updateCallState(CallState.disconnected);
          // Stop ringtone
          await _ringtoneService.stopRingtone();

          // Handle call ended
          await _handleCallEnded(eventCallId ?? _currentCallId);
          break;

        case Event.actionCallTimeout:
          debugPrint('⏰ Call timeout event for ID: $eventCallId.');
          callController.updateCallState(CallState.missed);
          // Stop ringtone
          await _ringtoneService.stopRingtone();

          // Handle call timeout
          await _handleCallTimeout(event.body as Map<String, dynamic>?);
          break;

        case Event.actionCallCallback:
          debugPrint('📞 Callback action received. Body: ${event.body}');
          // Handle missed call callback action
          // await _handleMissedCallCallback(event.body as Map<String, dynamic>?);
          break;

        default:
          debugPrint('⚠️ Unhandled call event: ${event.event}');
          break;
      }
    });
  }

  /// Handle when a call is ended through CallKit
  Future<void> _handleCallEnded(String? eventCallId) async {
    debugPrint(
        '📞 Handling call ended for call ID: $eventCallId. Current ID: $_currentCallId');

    final callIdToEnd = eventCallId ?? _currentCallId;
    if (callIdToEnd == null) {
      debugPrint('⚠️ No valid call ID to process');
      _resetCallState();
      return;
    }

    // Prevent duplicate handling
    if (_callsBeingEnded.contains(callIdToEnd)) {
      debugPrint(
          '📞 Already processing end for call ID $callIdToEnd. Ignoring.');
      return;
    }
    _callsBeingEnded.add(callIdToEnd);

    try {
      // Reset user's in-call status
      try {
        final response =
            await ApiService.updateMeetingStatus(callIdToEnd, 'ended');
        if (response.statusCode == 200) {
          debugPrint('✅ Call status updated to ended for $callIdToEnd');
        } else {
          debugPrint('⚠️ Failed to update call status: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('❌ Error updating call status: $e');
      }

      // Reset state if this is the current call
      if (_currentCallId == callIdToEnd) {
        _resetCallState();
      }
    } finally {
      _callsBeingEnded.remove(callIdToEnd);
    }
  }

  /// Handle when a call times out through CallKit
  Future<void> _handleCallTimeout(Map<String, dynamic>? body) async {
    final timedOutCallIdFromBody = body?['id']?.toString();
    debugPrint('⏰ Handling call timeout for call ID: $timedOutCallIdFromBody');

    final callIdToProcess = timedOutCallIdFromBody ?? _currentCallId;
    if (callIdToProcess == null) {
      debugPrint('⚠️ No valid call ID to process for timeout');
      _resetCallState();
      return;
    }

    // Prevent duplicate handling
    if (_callsBeingEnded.contains(callIdToProcess)) {
      debugPrint(
          '⏰ Already processing end for call ID $callIdToProcess. Ignoring.');
      return;
    }
    _callsBeingEnded.add(callIdToProcess);

    try {
      // End the call notification in CallKit
      await FlutterCallkitIncoming.endCall(callIdToProcess);
      debugPrint('✅ Ended CallKit UI for timed-out call: $callIdToProcess');

      // Update call status on backend to missed
      try {
        final response =
            await ApiService.updateMeetingStatus(callIdToProcess, 'missed');
        if (response.statusCode == 200) {
          debugPrint('✅ Call status updated to missed');
        } else {
          debugPrint('⚠️ Failed to update call status: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('❌ Error updating call status: $e');
      }

      // Show missed call notification
      Get.snackbar(
        'Missed Call',
        'You missed a call from ${body?['nameCaller'] ?? 'Someone'}',
        backgroundColor: Colors.grey[800],
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );

      // Reset state if needed
      if (_currentCallId == callIdToProcess) {
        _resetCallState();
      }
    } finally {
      _callsBeingEnded.remove(callIdToProcess);
    }
  }

  /// Reset the call state
  void _resetCallState() {
    debugPrint(
        '🔄 Resetting call state. CurrentCallId before reset: $_currentCallId');
    _isHandlingCall = false;
    _currentCallId = null;

    // Stop ringtone using the new service
    _ringtoneService.stopRingtone();

    // Reset the call controller state
    callController.resetCallState();

    debugPrint('✅ Call state reset complete');
  }

  /// End the current call programmatically
  Future<void> endCurrentCall({bool showMissedCallNotification = false}) async {
    if (_currentCallId != null) {
      debugPrint('📞 endCurrentCall called for: $_currentCallId');

      try {
        // If showing missed call notification is requested
        if (showMissedCallNotification) {
          // Fetch call data to include in the missed call notification
          try {
            final callData = await ApiService.getMeetingStatus(_currentCallId!);
            if (callData.statusCode == 200) {
              final data = json.decode(callData.body);
              final callerName = data['callerName'] ?? 'Missed Call';
              final callerImage = data['callerImage'] ?? '';

              // Show a missed call notification with callback option
              await FlutterCallkitIncoming.showMissCallNotification(
                CallKitParams(
                  id: _currentCallId!,
                  nameCaller: callerName,
                  handle: '',
                  type: 1,
                  duration: 0,
                  avatar: callerImage,
                  extra: <String, dynamic>{
                    'callerId': data['callerId'] ?? '',
                    'isVideo': data['type'] == 'video',
                    'isInstatalk': data['isInstatalk'] == true,
                    'timestamp': DateTime.now().millisecondsSinceEpoch,
                  },
                ),
              );

              // Update call status to missed
              await ApiService.updateMeetingStatus(_currentCallId!, 'missed');
            }
          } catch (e) {
            debugPrint('❌ Error showing missed call notification: $e');
          }
        }

        // End the call in CallKit
        await FlutterCallkitIncoming.endCall(_currentCallId!);

        // Stop ringtone
        await _ringtoneService.stopRingtone();

        // Update the call controller state
        callController.updateCallState(CallState.disconnected);
      } catch (e) {
        debugPrint('❌ Error in endCurrentCall: $e');
      } finally {
        _resetCallState();
      }
    } else {
      debugPrint('📞 endCurrentCall called, but no current call ID.');
    }
  }

  /// Clean up resources when service is disposed
  void dispose() {
    debugPrint('CallNotificationService disposing');
    _callEventSubscription?.cancel();
    _callEventSubscription = null;
    _ringtoneService.dispose();
    // Don't reset call state here - let controller handle it
    _isHandlingCall = false;
    _currentCallId = null;
  }
}
