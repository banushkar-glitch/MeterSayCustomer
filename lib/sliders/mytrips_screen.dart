import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/services/ride_service.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() =>
      _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color footerColor = Color(0xFF3C3A3A);
  static const Color green = Color(0xFF20B32A);
  static const Color orange = Color(0xFFF57C00);
  static const Color red = Color(0xFFE53935);

  static const double maxContentWidth = 600;

  int selectedTab = 0;
  final RideService _rideService = RideService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _rides = [];

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() => _isLoading = true);
    final response = await _rideService.getMyRides();
    if (!mounted) return;

    if (response['success'] == true && response['data'] != null) {
      final List<dynamic> list = response['data'];
      final List<Map<String, dynamic>> parsed = list.map((item) {
        final Map<String, dynamic> r = item is Map<String, dynamic> ? item : {};
        DateTime? dt;
        if (r['createdAt'] != null) {
          dt = DateTime.tryParse(r['createdAt'].toString());
        }

        final months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];

        String dateStr = 'Recent';
        String timeStr = '--:--';

        if (dt != null) {
          final local = dt.toLocal();
          dateStr = '${local.day} ${months[local.month - 1]}';
          final hour = local.hour > 12 ? local.hour - 12 : (local.hour == 0 ? 12 : local.hour);
          final period = local.hour >= 12 ? 'PM' : 'AM';
          final minuteStr = local.minute.toString().padLeft(2, '0');
          timeStr = '$hour:$minuteStr $period';
        }

        return {
          'from': (r['pickupAddress'] ?? 'Pickup point').toString(),
          'to': (r['dropAddress'] ?? 'Drop point').toString(),
          'date': dateStr,
          'time': timeStr,
          'status': (r['status'] ?? 'COMPLETED').toString().toUpperCase().trim(),
          'createdAt': dt,
        };
      }).toList();

      setState(() {
        _rides = parsed;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get displayedRides {
    final now = DateTime.now();
    return _rides.where((ride) {
      final DateTime? dt = ride['createdAt'];
      if (dt == null) return true;

      final diff = now.difference(dt);
      if (selectedTab == 0) {
        // Today
        return dt.year == now.year && dt.month == now.month && dt.day == now.day;
      } else if (selectedTab == 1) {
        // Weekly (7 days)
        return diff.inDays <= 7;
      } else {
        // Monthly (30 days)
        return diff.inDays <= 30;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final screenHeight = constraints.maxHeight;

          final headerHeight =
          (screenHeight * 0.116).clamp(76.0, 99.0);

          final footerHeight =
          (screenHeight * 0.116).clamp(76.0, 99.0);

          final contentWidth = screenWidth > maxContentWidth
              ? maxContentWidth
              : screenWidth;

          final scale = (screenWidth / 393).clamp(0.85, 1.0);

          return Column(
            children: [
              // FIXED HEADER
              _buildHeader(screenWidth, headerHeight, scale),

              // FIXED TABS AND SCROLLABLE RIDE LIST
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: Column(
                      children: [
                        _buildTabs(scale),

                        Expanded(
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator(color: yellow))
                              : RefreshIndicator(
                                  onRefresh: _loadTrips,
                                  color: yellow,
                                  child: displayedRides.isEmpty
                                      ? Center(
                                          child: SingleChildScrollView(
                                            physics: const AlwaysScrollableScrollPhysics(),
                                            child: Padding(
                                              padding: const EdgeInsets.all(24.0),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.history,
                                                    size: 48 * scale,
                                                    color: Colors.grey,
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    context.tr('No trips found'),
                                                    style: TextStyle(
                                                      fontFamily: 'Geologica',
                                                      fontSize: 16 * scale,
                                                      fontWeight: FontWeight.w500,
                                                      color: Colors.black54,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        )
                                      : ScrollConfiguration(
                                          behavior: ScrollConfiguration.of(context)
                                              .copyWith(scrollbars: false),
                                          child: ListView.builder(
                                            padding: EdgeInsets.only(
                                              top: 8 * scale,
                                              bottom: 12 * scale,
                                            ),
                                            physics:
                                                const AlwaysScrollableScrollPhysics(
                                              parent: BouncingScrollPhysics(),
                                            ),
                                            itemCount: displayedRides.length,
                                            itemBuilder: (context, index) {
                                              return _buildRideCard(
                                                displayedRides[index],
                                                scale,
                                              );
                                            },
                                          ),
                                        ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // FIXED FOOTER
              _buildFooter(footerHeight),
            ],
          );
        },
      ),
    );
  }

  // HEADER
  Widget _buildHeader(
      double width,
      double height,
      double scale,
      ) {
    return Container(
      height: height,
      width: double.infinity,
      color: yellow,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: width * 0.025,
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back,
                size: 32 * scale,
                color: Colors.black,
              ),
            ),
          ),

          Text(
            context.tr('My Trips'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Geologica',
              fontSize: 20 * scale,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),

          Positioned(
            right: width * 0.055,
            child: Icon(
              Icons.notifications_none,
              size: 36 * scale,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // TODAY / WEEKLY / MONTHLY TABS
  Widget _buildTabs(double scale) {
    final tabs = ['Today', 'Weekly', 'Monthly'];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 20 * scale,
        vertical: 16 * scale,
      ),
      child: Row(
        children: List.generate(
          tabs.length,
              (index) {
            final isSelected = selectedTab == index;

            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedTab = index;
                  });
                },
                child: Container(
                  height: 32 * scale,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFD0D0D0)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    context.tr(tabs[index]),
                    style: TextStyle(
                      fontFamily: 'Geologica',
                      fontSize: 14 * scale,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // RIDE DETAILS
  Widget _buildRideCard(
      Map<String, dynamic> ride,
      double scale,
      ) {
    final String status = (ride['status'] ?? 'COMPLETED').toString();
    final bool isCompleted = status == 'RIDE_COMPLETED' || status == 'COMPLETED';
    final bool isCancelled = status == 'CANCELLED';

    final Color statusColor = isCompleted
        ? green
        : isCancelled
            ? red
            : orange;

    final IconData statusIcon = isCompleted
        ? Icons.check_circle
        : isCancelled
            ? Icons.cancel
            : Icons.timelapse;

    final String statusText = isCompleted
        ? 'Completed'
        : isCancelled
            ? 'Cancelled'
            : 'Ongoing';

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 30 * scale,
        vertical: 12 * scale,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // PICKUP, DROP AND DATE/TIME
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLocationRow(
                  color: const Color(0xFF70A53A),
                  location: ride['from'] ?? '',
                  scale: scale,
                ),

                SizedBox(height: 5 * scale),

                _buildLocationRow(
                  color: Colors.red,
                  location: ride['to'] ?? '',
                  scale: scale,
                ),

                SizedBox(height: 7 * scale),

                // FIXED DATE AND TIME OVERFLOW
                Padding(
                  padding: EdgeInsets.only(left: 22 * scale),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          ride['date'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10 * scale,
                            fontWeight: FontWeight.w300,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      SizedBox(width: 8 * scale),

                      Container(
                        height: 12 * scale,
                        width: 1,
                        color: Colors.grey,
                      ),

                      SizedBox(width: 8 * scale),

                      Expanded(
                        flex: 5,
                        child: Text(
                          ride['time'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 10 * scale,
                            fontWeight: FontWeight.w300,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 5 * scale),

          // STATUS INDICATOR
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                statusIcon,
                color: statusColor,
                size: 16 * scale,
              ),

              SizedBox(width: 5 * scale),

              Text(
                context.tr(statusText),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11 * scale,
                  fontWeight: FontWeight.w400,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // LOCATION ROW
  Widget _buildLocationRow({
    required Color color,
    required String location,
    required double scale,
  }) {
    return Row(
      children: [
        Icon(
          Icons.location_on,
          size: 16 * scale,
          color: color,
        ),

        SizedBox(width: 6 * scale),

        Expanded(
          child: Text(
            location,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Geologica',
              fontSize: 13 * scale,
              fontWeight: FontWeight.w300,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  // FIXED FOOTER
  Widget _buildFooter(double height) {
    return Container(
      width: double.infinity,
      height: height,
      color: footerColor,
    );
  }
}
