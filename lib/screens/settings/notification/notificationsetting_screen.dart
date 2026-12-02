import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String time;
  final String date;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.date,
    this.isRead = false,
  });

  // API RESPONSE MAPPING
  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      time: json['time'] ?? '',
      date: json['date'] ?? '',
      isRead: json['isRead'] ?? false,
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);
  static const Color buttonColor = Color(0xFF4C4545);
  static const Color dotColor = Color(0xFFF2D564);

  // SAMPLE DATA
  // Replace this list with notifications received from your API.
  final List<AppNotification> notifications = [
    AppNotification(
      id: '1',
      title: 'Payment Received',
      message: 'You have received 584 for trip to MG Road. Pune',
      time: '10:30 AM',
      date: '',
      isRead: false,
    ),
    AppNotification(
      id: '2',
      title: 'New Ride Request',
      message: 'New ride request from Swargate to Katraj. Pune',
      time: '09:15 AM',
      date: '',
      isRead: false,
    ),
    AppNotification(
      id: '3',
      title: 'Document Expiring Soon',
      message: 'Your Driving License will expire on 12 May 2025',
      time: '',
      date: 'Yesterday',
      isRead: true,
    ),
    AppNotification(
      id: '4',
      title: 'Special Offer',
      message: 'Complete 20 rides this week and get extra 300 bonus',
      time: '',
      date: '2 May 2025',
      isRead: true,
    ),
    AppNotification(
      id: '5',
      title: 'Account Verified',
      message:
      'Congratulations! Your account has been successfully verified.',
      time: '',
      date: '1 May 2025',
      isRead: true,
    ),
  ];

  bool pushNotificationsEnabled = false;

  // API PLACEHOLDER: FETCH NOTIFICATIONS
  Future<void> fetchNotificationsFromApi() async {
    // TODO:
    // Call your backend GET notifications API.
    // Convert the response JSON into AppNotification objects.
    // Update the notifications list using setState().
  }

  // API PLACEHOLDER: MARK ONE NOTIFICATION AS READ
  Future<void> markNotificationAsRead(String notificationId) async {
    // TODO:
    // Call backend API to mark this notification as read.
    // Example: PUT /api/notifications/{notificationId}/read
  }

  // API PLACEHOLDER: MARK ALL AS READ
  Future<void> markAllNotificationsAsRead() async {
    setState(() {
      for (final notification in notifications) {
        notification.isRead = true;
      }
    });

    // TODO:
    // Call backend API to mark all notifications as read.
  }

  // API PLACEHOLDER: ENABLE PUSH NOTIFICATIONS
  Future<void> updatePushNotificationSettings() async {
    // TODO:
    // Connect Firebase Cloud Messaging (FCM).
    // Request notification permission.
    // Register device token with your backend.
  }

  void onNotificationTap(AppNotification notification) {
    if (!notification.isRead) {
      setState(() {
        notification.isRead = true;
      });

      markNotificationAsRead(notification.id);
    }

    // TODO:
    // Open the relevant screen based on notification type.
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = screen.width;
    final double height = screen.height;

    final double headerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double footerHeight =
    (height * 0.116).clamp(76.0, 110.0);

    final double horizontalPadding =
    (width * 0.051).clamp(16.0, 30.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox.expand(
        child: Column(
          children: [

            // FIXED HEADER
            SizedBox(
              width: double.infinity,
              height: headerHeight,
              child: ColoredBox(
                color: yellow,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 8,
                      child: IconButton(
                        onPressed: () {
                          Navigator.maybePop(context);
                        },
                        icon: Icon(
                          Icons.arrow_back,
                          size: (width * 0.085).clamp(27.0, 35.0),
                          color: Colors.black,
                        ),
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.20,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.tr('Notifications'),
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize:
                            (width * 0.051).clamp(17.0, 22.0),
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),

                    Positioned(
                      right: width * 0.045,
                      child: Icon(
                        Icons.notifications_none,
                        size: (width * 0.09).clamp(29.0, 36.0),
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // SCROLLABLE NOTIFICATIONS
            Expanded(
              child: ScrollConfiguration(
                behavior: const ScrollBehavior().copyWith(
                  scrollbars: false,
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    12,
                    horizontalPadding,
                    16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 850,
                      ),
                      child: Column(
                        children: [

                          // MARK ALL AS READ
                          SizedBox(
                            width: double.infinity,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: markAllNotificationsAsRead,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  context.tr('Mark all as read'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: (width * 0.031)
                                        .clamp(11.0, 14.0),
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFF2C94C),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          Divider(
                            height: 1,
                            thickness: 1,
                            color: Colors.black.withValues(alpha: 0.20),
                          ),

                          // NOTIFICATION LIST
                          ListView.separated(
                            shrinkWrap: true,
                            physics:
                            const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: notifications.length,
                            separatorBuilder: (context, index) {
                              return Divider(
                                height: 1,
                                thickness: 1,
                                color: Colors.black.withValues(
                                  alpha: 0.20,
                                ),
                              );
                            },
                            itemBuilder: (context, index) {
                              final notification =
                              notifications[index];

                              return InkWell(
                                onTap: () {
                                  onNotificationTap(notification);
                                },
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: (width * 0.047)
                                        .clamp(15.0, 21.0),
                                    horizontal: 5,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [

                                      // TITLE AND MESSAGE
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [

                                            Text(
                                              context.tr(notification.title),
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: (width * 0.031)
                                                    .clamp(11.0, 14.0),
                                                fontWeight:
                                                FontWeight.w600,
                                                color: Colors.black,
                                              ),
                                            ),

                                            SizedBox(height: 6),

                                            Text(
                                              context.tr(notification.message),
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: (width * 0.031)
                                                    .clamp(11.0, 14.0),
                                                fontWeight:
                                                FontWeight.w300,
                                                height: 1.25,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      SizedBox(width: 8),

                                      // DATE, TIME AND UNREAD DOT
                                      SizedBox(
                                        width: (width * 0.17)
                                            .clamp(62.0, 100.0),
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                          children: [

                                            Text(
                                              notification.time.isNotEmpty
                                                  ? context.tr(notification.time)
                                                  : context.tr(notification.date),
                                              textAlign: TextAlign.right,
                                              maxLines: 2,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: (width * 0.031)
                                                    .clamp(10.0, 13.0),
                                                fontWeight:
                                                FontWeight.w300,
                                                color: Colors.black87,
                                              ),
                                            ),

                                            if (!notification.isRead)
                                              Padding(
                                                padding:
                                                const EdgeInsets.only(
                                                  top: 16,
                                                  right: 14,
                                                ),
                                                child: Container(
                                                  width: (width * 0.038)
                                                      .clamp(12.0, 16.0),
                                                  height: (width * 0.038)
                                                      .clamp(12.0, 16.0),
                                                  decoration:
                                                  const BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: dotColor,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // FIXED ENABLE PUSH NOTIFICATIONS SECTION
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: (width * 0.075).clamp(20.0, 36.0),
                vertical: (width * 0.045).clamp(14.0, 20.0),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 850,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.black.withValues(alpha: 0.20),
                      ),

                      SizedBox(height: 18),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [

                          Icon(
                            Icons.notifications_none,
                            size: (width * 0.065).clamp(23.0, 30.0),
                            color: Colors.black,
                          ),

                          SizedBox(width: width * 0.035),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [

                                Text(
                                  context.tr('Enable Push Notifications'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: (width * 0.026)
                                        .clamp(9.0, 12.0),
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                ),

                                SizedBox(height: 2),

                                Text(
                                  context.tr('Get real-time updates and never\nmiss important alerts'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: (width * 0.023)
                                        .clamp(8.0, 10.0),
                                    fontWeight: FontWeight.w300,
                                    height: 1.2,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: 8),

                          SizedBox(
                            height: (width * 0.059)
                                .clamp(23.0, 30.0),
                            child: ElevatedButton(
                              onPressed: () async {
                                await updatePushNotificationSettings();

                                if (!mounted) return;

                                setState(() {
                                  pushNotificationsEnabled = true;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: buttonColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal:
                                  (width * 0.025).clamp(9.0, 14.0),
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(5),
                                ),
                              ),
                              child: Text(
                                pushNotificationsEnabled
                                    ? context.tr('Enabled')
                                    : context.tr('Update Now'),
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: (width * 0.023)
                                      .clamp(8.0, 10.0),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // FIXED FOOTER
            Container(
              width: double.infinity,
              height: footerHeight,
              color: dark,
            ),
          ],
        ),
      ),
    );
  }
}