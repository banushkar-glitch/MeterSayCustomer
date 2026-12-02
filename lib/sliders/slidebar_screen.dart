import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/mapscreen.dart';
import 'package:metersay_app/services/ride_service.dart';
import 'package:metersay_app/sliders/mytrips_screen.dart';

class CustomerDashboardScreen extends StatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  State<CustomerDashboardScreen> createState() => _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState extends State<CustomerDashboardScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  final RideService _rideService = RideService();
  bool _isLoading = true;
  int _totalTrips = 0;
  int _completedTrips = 0;
  int _ongoingTrips = 0;
  int _cancelledTrips = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    final response = await _rideService.getCustomerStats();
    if (!mounted) return;

    if (response['success'] == true && response['data'] != null) {
      final data = response['data'];
      setState(() {
        _totalTrips = (data['totalTrips'] as num?)?.toInt() ?? 0;
        _completedTrips = (data['completedTrips'] as num?)?.toInt() ?? 0;
        _ongoingTrips = (data['ongoingTrips'] as num?)?.toInt() ?? 0;
        _cancelledTrips = (data['cancelledTrips'] as num?)?.toInt() ?? 0;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double width = screen.width;
    final double height = screen.height;

    final double headerHeight = (height * 0.116).clamp(76.0, 110.0);
    final double footerHeight = (height * 0.116).clamp(76.0, 110.0);
    final double horizontalPadding = (width * 0.058).clamp(18.0, 30.0);
    final double titleSize = (width * 0.051).clamp(17.0, 22.0);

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
                        onPressed: () => Navigator.maybePop(context),
                        icon: Icon(
                          Icons.arrow_back,
                          size: (width * 0.085).clamp(27.0, 35.0),
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: width * 0.18),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          context.tr('Customer Dashboard'),
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: titleSize,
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

            // MIDDLE CONTENT
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: yellow))
                  : RefreshIndicator(
                      onRefresh: _loadStats,
                      color: yellow,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          20,
                          horizontalPadding,
                          20,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 600),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('Ride Overview'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: (width * 0.051).clamp(18.0, 22.0),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  context.tr('Your ride activity and trip statistics.'),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: (width * 0.035).clamp(12.0, 15.0),
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 20),

                                // 2x2 STATS GRID
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: context.tr('Total Trips'),
                                        count: '$_totalTrips',
                                        icon: Icons.directions_car,
                                        color: const Color(0xFF1E88E5),
                                        bgColor: const Color(0xFFE3F2FD),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: context.tr('Completed'),
                                        count: '$_completedTrips',
                                        icon: Icons.check_circle,
                                        color: const Color(0xFF2E7D32),
                                        bgColor: const Color(0xFFE8F5E9),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildStatCard(
                                        title: context.tr('Ongoing'),
                                        count: '$_ongoingTrips',
                                        icon: Icons.timelapse,
                                        color: const Color(0xFFF57C00),
                                        bgColor: const Color(0xFFFFF3E0),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: _buildStatCard(
                                        title: context.tr('Cancelled'),
                                        count: '$_cancelledTrips',
                                        icon: Icons.cancel,
                                        color: const Color(0xFFC62828),
                                        bgColor: const Color(0xFFFFEBEE),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 28),

                                // QUICK ACTIONS
                                Text(
                                  context.tr('Quick Actions'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: (width * 0.046).clamp(16.0, 20.0),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // BUTTON: VIEW MY TRIPS
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const RideHistoryScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.history, color: Colors.black),
                                    label: Text(
                                      context.tr('View My Trips'),
                                      style: const TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: yellow,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // BUTTON: BOOK A NEW RIDE
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const MappingScreen(),
                                        ),
                                        (route) => false,
                                      );
                                    },
                                    icon: const Icon(Icons.local_taxi, color: Colors.black),
                                    label: Text(
                                      context.tr('Book a New Ride'),
                                      style: const TextStyle(
                                        fontFamily: 'Geologica',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Colors.black26),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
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

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Text(
                count,
                style: TextStyle(
                  fontFamily: 'Geologica',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
