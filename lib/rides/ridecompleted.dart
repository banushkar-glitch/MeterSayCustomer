import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/mapscreen.dart';
import 'package:metersay_app/rides/ridereview.dart';
import 'package:metersay_app/services/active_ride_manager.dart';
import 'package:metersay_app/services/location_service.dart';
import 'package:metersay_app/services/ride_service.dart';

class RideCompletedScreen extends StatefulWidget {
  final int? rideId;
  final int? driverId;
  final String? driverName;
  final String? autoNumber;
  final String? pickupAddress;
  final String? dropAddress;
  final double? pickupLatitude;
  final double? pickupLongitude;
  final double? dropLatitude;
  final double? dropLongitude;

  const RideCompletedScreen({
    super.key,
    this.rideId,
    this.driverId,
    this.driverName,
    this.autoNumber,
    this.pickupAddress,
    this.dropAddress,
    this.pickupLatitude,
    this.pickupLongitude,
    this.dropLatitude,
    this.dropLongitude,
  });

  @override
  State<RideCompletedScreen> createState() =>
      _RideCompletedScreenState();
}

class _RideCompletedScreenState
    extends State<RideCompletedScreen> {

  GoogleMapController? _googleMapController;
  BitmapDescriptor _pickupMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
  BitmapDescriptor _destinationMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
  List<LatLng> _routePoints = [];

  // =========================================================
  // REVIEW STATE
  // =========================================================

  int selectedRating = 0;

  bool showReviewBox = false;

  final TextEditingController reviewController =
  TextEditingController();
  final RideService _rideService = RideService();
  bool _isSubmittingReview = false;
  bool _hasSubmittedReview = false;

  @override
  void initState() {
    super.initState();
    debugPrint('[RideCompleted] Opened with rideId: ${widget.rideId}, driverId: ${widget.driverId}');
    ActiveRideManager.instance.clearActiveRide();
    _loadMarkerIcons();
    _fetchRoute();
  }

  Future<void> _loadMarkerIcons() async {
    final pickup = await LocationService.getPickupMarkerIcon();
    final dest = await LocationService.getDestinationMarkerIcon();
    if (!mounted) return;
    setState(() {
      _pickupMarkerIcon = pickup;
      _destinationMarkerIcon = dest;
    });
  }

  Future<void> _fetchRoute() async {
    if (widget.pickupLatitude != null && widget.pickupLongitude != null &&
        widget.dropLatitude != null && widget.dropLongitude != null) {
      final start = LatLng(widget.pickupLatitude!, widget.pickupLongitude!);
      final end = LatLng(widget.dropLatitude!, widget.dropLongitude!);
      final details = await LocationService.getShortestRoute(start, end);
      if (!mounted) return;
      setState(() {
        _routePoints = details.polylinePoints;
      });
      _fitBounds();
    }
  }

  void _fitBounds() {
    if (widget.pickupLatitude != null && widget.pickupLongitude != null &&
        widget.dropLatitude != null && widget.dropLongitude != null &&
        _googleMapController != null) {
      final double minLat = min(widget.pickupLatitude!, widget.dropLatitude!);
      final double maxLat = max(widget.pickupLatitude!, widget.dropLatitude!);
      final double minLng = min(widget.pickupLongitude!, widget.dropLongitude!);
      final double maxLng = max(widget.pickupLongitude!, widget.dropLongitude!);

      _googleMapController!.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          50,
        ),
      );
    }
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final double screenWidth =
        MediaQuery.of(context).size.width;

    final double screenHeight =
        MediaQuery.of(context).size.height;

    final bool isDesktop =
        screenWidth >= 900;

    final bool isTablet =
        screenWidth >= 600 && screenWidth < 900;

    // =========================================================
    // RESPONSIVE CONTENT WIDTH
    // =========================================================

    final double contentWidth = isDesktop
        ? 500
        : isTablet
        ? 480
        : screenWidth;

    // =========================================================
    // RESPONSIVE HEADER HEIGHT
    // =========================================================

    final double headerHeight = isDesktop
        ? 80
        : isTablet
        ? 80
        : 80;

    // =========================================================
    // RESPONSIVE FOOTER HEIGHT
    // =========================================================

    final double footerHeight = isDesktop
        ? 80
        : isTablet
        ? 80
        : 80;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF808080),
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),

      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,

        body: Center(
          child: SizedBox(
            width: contentWidth,
            height: screenHeight,

            child: Column(
              children: [
                // SPACE ABOVE HEADER
                SizedBox(
                  height: MediaQuery.of(context).padding.top,
                ),
                // =================================================
                // HEADER
                // =================================================

                SizedBox(
                  height: headerHeight,

                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFFFD329),

                    child: Stack(
                      children: [

                        // =================================================
                        // MENU
                        // =================================================

                        Positioned(
                          left: screenWidth * 0.055,
                          top: headerHeight * 0.30,

                          child: Icon(
                            Icons.menu,

                            size: isDesktop
                                ? 30
                                : isTablet
                                ? 32
                                : 28,

                            color: const Color(0xFF1E1E1E),
                          ),
                        ),

                        // =================================================
                        // TITLE
                        // =================================================

                        Positioned.fill(
                          child: Center(
                            child: Text(
                              context.tr('Ride Completed'),

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                fontFamily: 'Geologica',

                                fontSize: isDesktop
                                    ? 21
                                    : isTablet
                                    ? 20
                                    : 20,

                                fontWeight:
                                FontWeight.w500,

                                height: 1.4,

                                letterSpacing: -0.02,

                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),

                        // =================================================
                        // NOTIFICATION
                        // =================================================

                        Positioned(
                          right: screenWidth * 0.055,
                          top: headerHeight * 0.29,

                          child: Icon(
                            Icons.notifications_none,

                            size: isDesktop
                                ? 28
                                : isTablet
                                ? 38
                                : 26,

                            color: const Color(0xFF1E1E1E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // =================================================
                // BODY
                // ONLY THIS AREA WILL SCROLL
                // =================================================

                Expanded(
                  child: SingleChildScrollView(
                    physics:
                    const BouncingScrollPhysics(),

                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop
                            ? 25
                            : isTablet
                            ? 22
                            : screenWidth * 0.043,
                      ),

                      child: Column(
                        children: [

                          // =================================================
// PART 2 — SUCCESS SECTION
// =================================================

// SKIP
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: 8,
                                right: screenWidth * 0.02,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  // Skip review -> Back to Map Home
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const MappingScreen(),
                                    ),
                                    (route) => false,
                                  );
                                },
                                child: Text(
                                  context.tr('Skip'),
                                  style: TextStyle(
                                    fontFamily: 'Geologica',
                                    fontSize: isDesktop
                                        ? 16
                                        : isTablet
                                        ? 15
                                        : screenWidth * 0.041,
                                    fontWeight: FontWeight.w400,
                                    color: const Color(0xFF3C3A3A),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ),

// =================================================
// SUCCESS ICON
// =================================================

                          SizedBox(
                            height: isDesktop
                                ? 120
                                : isTablet
                                ? 115
                                : screenWidth * 0.34,

                            width: isDesktop
                                ? 120
                                : isTablet
                                ? 115
                                : screenWidth * 0.34,

                            child: Image.asset(
                              'assets/check.png',
                              fit: BoxFit.contain,
                            ),
                          ),

// =================================================
// RIDE COMPLETED TEXT
// =================================================



                          Text(
                            context.tr('Ride Completed!'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: isDesktop
                                  ? 24
                                  : isTablet
                                  ? 19
                                  : screenWidth * 0.043,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),

// =================================================
// EXPERIENCE TEXT
// =================================================

                          const SizedBox(height: 7),

                          Text(
                            context.tr('How was your experience?'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: isDesktop
                                  ? 20
                                  : isTablet
                                  ? 20
                                  : screenWidth * 0.045,
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),

                          const SizedBox(height: 8),
                          // =================================================
                          // PART 2.5 — PHYSICAL AUTO METER REMINDER
                          // =================================================

                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF9E6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFFFD329),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFD329),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.speed,
                                    color: Colors.black,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        context.tr('Pay by Physical Auto Meter'),
                                        style: const TextStyle(
                                          fontFamily: 'Geologica',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        context.tr('Please pay the fare shown on the auto meter directly to the driver in cash or via UPI.'),
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          height: 1.3,
                                          color: Color(0xFF3C3A3A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 4),

                          // =================================================
// PART 3 — RIDE MAP
// =================================================

                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              isDesktop
                                  ? 30
                                  : isTablet
                                  ? 28
                                  : screenWidth * 0.076,
                            ),

                            child: SizedBox(
                              width: double.infinity,

                              height: isDesktop
                                  ? 240
                                  : isTablet
                                  ? 225
                                  : screenWidth * 0.529,

                              child: (widget.pickupLatitude != null &&
                                      widget.pickupLongitude != null &&
                                      widget.dropLatitude != null &&
                                      widget.dropLongitude != null)
                                  ? GoogleMap(
                                      initialCameraPosition: CameraPosition(
                                        target: LatLng(
                                          (widget.pickupLatitude! + widget.dropLatitude!) / 2,
                                          (widget.pickupLongitude! + widget.dropLongitude!) / 2,
                                        ),
                                        zoom: 13.5,
                                      ),
                                      onMapCreated: (controller) {
                                        _googleMapController = controller;
                                        _fitBounds();
                                      },
                                      myLocationEnabled: false,
                                      myLocationButtonEnabled: false,
                                      zoomControlsEnabled: false,
                                      mapToolbarEnabled: false,
                                      markers: {
                                        Marker(
                                          markerId: const MarkerId('pickup'),
                                          position: LatLng(widget.pickupLatitude!, widget.pickupLongitude!),
                                          icon: _pickupMarkerIcon,
                                          anchor: const Offset(0.5, 1.0),
                                          infoWindow: InfoWindow(title: 'Pickup: ${widget.pickupAddress ?? ""}'),
                                        ),
                                        Marker(
                                          markerId: const MarkerId('drop'),
                                          position: LatLng(widget.dropLatitude!, widget.dropLongitude!),
                                          icon: _destinationMarkerIcon,
                                          anchor: const Offset(0.5, 1.0),
                                          infoWindow: InfoWindow(title: 'Drop: ${widget.dropAddress ?? ""}'),
                                        ),
                                      },
                                      polylines: {
                                        if (_routePoints.isNotEmpty)
                                          Polyline(
                                            polylineId: const PolylineId('completed_route'),
                                            points: _routePoints,
                                            width: 5,
                                            color: const Color(0xFFFFD329),
                                          ),
                                      },
                                    )
                                  : Image.asset(
                                      'assets/maps.png',
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // =================================================
// PART 4 — RATE YOUR EXPERIENCE
// =================================================

                          Text(
                            context.tr('Rate your Experience'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Geologica',
                              fontSize: isDesktop
                                  ? 21
                                  : isTablet
                                  ? 20
                                  : 20,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            context.tr('Your feedback helps us improve'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Geologica',
                              fontSize: isDesktop
                                  ? 20
                                  : isTablet
                                  ? 20
                                  : screenWidth * 0.045,
                              fontWeight: FontWeight.w400,
                              color: Colors.black,
                            ),
                          ),

                          const SizedBox(height: 12),

// =================================================
// CLICKABLE STARS
// =================================================

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(
                              5,
                                  (index) {
                                final int starNumber = index + 1;

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedRating = starNumber;
                                    });
                                  },

                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isDesktop
                                          ? 4
                                          : isTablet
                                          ? 4
                                          : screenWidth * 0.015,
                                    ),

                                    child: Icon(
                                      starNumber <= selectedRating
                                          ? Icons.star
                                          : Icons.star_border,

                                      size: isDesktop
                                          ? 40
                                          : isTablet
                                          ? 35
                                          : screenWidth * 0.085,

                                      color: starNumber <= selectedRating
                                          ? const Color(0xFFFFD329)
                                          : Colors.grey,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 15),
                          // =================================================
// PART 5 — WRITE A REVIEW
// =================================================

                          GestureDetector(
                            onTap: () {
                              setState(() {
                                showReviewBox = !showReviewBox;
                              });
                            },

                            child: Text(
                              context.tr('Write a review (optional)'),
                              textAlign: TextAlign.center,

                              style: TextStyle(
                                fontFamily: 'Geologica',

                                fontSize: isDesktop
                                    ? 18
                                    : isTablet
                                    ? 16
                                    : screenWidth * 0.041,

                                fontWeight: FontWeight.w400,

                                color: Colors.black,

                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),

// =================================================
// REVIEW BOX — APPEARS ONLY AFTER CLICK
// =================================================

                          if (showReviewBox) ...[
                            const SizedBox(height: 12),

                            Container(
                              width: double.infinity,

                              constraints: BoxConstraints(
                                minHeight: 40,
                                maxHeight: 110,
                              ),

                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.grey.shade400,
                                  width: 1,
                                ),
                              ),

                              child: TextField(
                                controller: reviewController,

                                maxLines: null,

                                expands: true,

                                textAlignVertical:
                                TextAlignVertical.top,

                                style: TextStyle(
                                  fontFamily: 'Geologica',

                                  fontSize: isDesktop
                                      ? 14
                                      : isTablet
                                      ? 13
                                      : screenWidth * 0.034,

                                  color: Colors.black,
                                ),

                                decoration: InputDecoration(
                                  hintText: context.tr('Write your review...'),
                                  hintStyle: TextStyle(
                                    fontFamily: 'Geologica',

                                    fontSize: isDesktop
                                        ? 14
                                        : isTablet
                                        ? 13
                                        : screenWidth * 0.034,

                                    color: Colors.grey,
                                  ),

                                  border: InputBorder.none,

                                  contentPadding:
                                  const EdgeInsets.all(12),
                                ),
                              ),

                            ),

                          ],

                          const SizedBox(height: 20),
                          // =================================================
// PART 6 — SUBMIT REVIEW BUTTON
// =================================================

                          SizedBox(
                            width: double.infinity,

                            height: isDesktop
                                ? 46
                                : isTablet
                                ? 44
                                : screenWidth * 0.102,

                            child: ElevatedButton(
                              onPressed: (_isSubmittingReview || _hasSubmittedReview)
                                  ? null
                                  : () async {
                                      FocusScope.of(context).unfocus();

                                      final int ratingToSend = selectedRating > 0 ? selectedRating : 5;
                                      final String? reviewToSend = reviewController.text.trim().isNotEmpty
                                          ? reviewController.text.trim()
                                          : null;

                                      if (widget.rideId != null) {
                                        setState(() => _isSubmittingReview = true);
                                        debugPrint('[RideCompleted] Submitting review for booking ID: ${widget.rideId}, driver ID: ${widget.driverId}, rating: $ratingToSend');
                                        final result = await _rideService.submitRating(
                                          widget.rideId!,
                                          ratingToSend,
                                          reviewToSend,
                                          driverId: widget.driverId,
                                        );

                                        if (!mounted) return;
                                        setState(() {
                                          _isSubmittingReview = false;
                                          if (result['success'] == true) {
                                            _hasSubmittedReview = true;
                                            debugPrint('[RideCompleted] Review submission successful!');
                                          }
                                        });

                                        if (result['success'] == false) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(result['message'] ?? context.tr('Unable to submit review')),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                          return;
                                        }
                                      }

                                      if (!mounted) return;

                                      Navigator.pushAndRemoveUntil(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const RideReviewScreen(),
                                        ),
                                        (route) => false,
                                      );

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            context.tr('Review submitted successfully! Thank you.'),
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    },

                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFEA08),

                                foregroundColor: Colors.black,

                                elevation: 0,

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),

                              child: _isSubmittingReview
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.0,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                      ),
                                    )
                                  : Text(
                                      context.tr('Submit Review'),

                                      style: TextStyle(
                                        fontFamily: 'Geologica',

                                        fontSize: isDesktop
                                            ? 13
                                            : isTablet
                                            ? 12
                                            : screenWidth * 0.031,

                                        fontWeight: FontWeight.w700,

                                        color: Colors.black,
                                      ),
                                    ),
                            ),
                          ),

// Bottom spacing so content doesn't touch footer
                          SizedBox(
                            height: isDesktop
                                ? 30
                                : isTablet
                                ? 28
                                : 25,
                          ),


                        ],
                      ),
                    ),
                  ),
                ),



                // =================================================
                // FIXED FOOTER
                // =================================================

                SizedBox(
                  height: footerHeight,

                  width: double.infinity,

                  child: Container(
                    color: const Color(0xFF3C3A3A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}