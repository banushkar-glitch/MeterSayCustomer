import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/bookride.dart';
import 'package:metersay_app/services/location_service.dart';
import 'package:metersay_app/services/location_history_service.dart';

class DestinationMapScreen extends StatefulWidget {
  final String? pickupAddress;
  final double? pickupLatitude;
  final double? pickupLongitude;
  final String? initialDropAddress;
  final double? initialDropLatitude;
  final double? initialDropLongitude;

  const DestinationMapScreen({
    Key? key,
    this.pickupAddress,
    this.pickupLatitude,
    this.pickupLongitude,
    this.initialDropAddress,
    this.initialDropLatitude,
    this.initialDropLongitude,
  }) : super(key: key);

  @override
  State<DestinationMapScreen> createState() =>
      _DestinationMapScreenState();
}

class _DestinationMapScreenState
    extends State<DestinationMapScreen> {

  GoogleMapController? _googleMapController;
  LatLng currentCenter = LocationService.defaultLocation;
  String destinationAddress = "Locating drop position...";
  double? destinationLatitude;
  double? destinationLongitude;
  bool isGeocoding = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialDropAddress != null && widget.initialDropAddress!.isNotEmpty) {
      destinationAddress = widget.initialDropAddress!;
    }
    if (widget.initialDropLatitude != null && widget.initialDropLongitude != null) {
      currentCenter = LatLng(widget.initialDropLatitude!, widget.initialDropLongitude!);
      destinationLatitude = currentCenter.latitude;
      destinationLongitude = currentCenter.longitude;
    } else if (widget.pickupLatitude != null && widget.pickupLongitude != null) {
      currentCenter = LatLng(widget.pickupLatitude!, widget.pickupLongitude!);
      destinationLatitude = currentCenter.latitude;
      destinationLongitude = currentCenter.longitude;
    } else {
      _initLocation();
    }
  }

  Future<void> _initLocation() async {
    final pos = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      currentCenter = pos;
      destinationLatitude = pos.latitude;
      destinationLongitude = pos.longitude;
    });
    _googleMapController?.animateCamera(
      CameraUpdate.newLatLngZoom(pos, 16.0),
    );
    _reverseGeocode(pos.latitude, pos.longitude);
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    setState(() => isGeocoding = true);
    final addr = await LocationService.getAddressFromCoordinates(lat, lng);
    if (!mounted) return;
    setState(() {
      destinationAddress = addr;
      isGeocoding = false;
    });
  }


  @override
  void dispose() {
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {

        final double screenWidth = constraints.maxWidth;
        final double screenHeight = constraints.maxHeight;

        // ======================================================
        // RESPONSIVE BREAKPOINTS
        // ======================================================

        final bool isMobile = screenWidth < 600;

        final bool isTablet =
            screenWidth >= 600 && screenWidth < 1024;

        final bool isDesktop =
            screenWidth >= 1024;


        // ======================================================
        // RESPONSIVE SIZES
        // ======================================================

        final double headerHeight =
        isDesktop ? 80 : 80;

        final double footerHeight =
        isDesktop ? 80 : 80;

        final double horizontalPadding =
        isDesktop
            ? 40
            : isTablet
            ? 30
            : 20;

        final double panelHeight =
        isDesktop
            ? 240
            : isTablet
            ? 225
            : 195;

        final double backButtonSize =
        isDesktop ? 52 : 40;

        final double titleSize =
        isDesktop ? 28 : 20;

        final double contentMaxWidth =
        isDesktop
            ? 500
            : isTablet
            ? 480
            : screenWidth;


        return Scaffold(
          backgroundColor: Colors.white,

          // ==================================================
          // KEEP HEADER / FOOTER FIXED WHEN KEYBOARD OPENS
          // ==================================================

          resizeToAvoidBottomInset: false,

          body: SafeArea(
            child: Column(
              children: [

                // ==================================================
                // HEADER
                // ==================================================

                // ==================================================
// FIXED DASHBOARD HEADER
// ==================================================

                SizedBox(
                  width: double.infinity,
                  height: headerHeight,

                  child: Container(
                    color: const Color(0xFFFFD329),

                    child: Stack(
                      alignment: Alignment.center,

                      children: [

                        // ==================================================
                        // menu icon
                        // ==================================================

                        Align(
                          alignment: Alignment.centerLeft,

                          child: Padding(
                            padding: EdgeInsets.only(
                              left: isDesktop
                                  ? 25
                                  : isTablet
                                  ? 22
                                  : 20,
                            ),

                            child: IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },

                              padding: EdgeInsets.zero,

                              icon: Icon(
                                Icons.menu,
                                color: const Color(0xFF1D1B20),
                                size: isDesktop
                                    ? 30
                                    : isTablet
                                    ? 37
                                    : 28,
                              ),
                            ),
                          ),
                        ),

                        // ==================================================
                        // DASHBOARD TITLE
                        // ==================================================

                        Center(
                          child: Text(
                            context.tr("Dashboard"),

                            textAlign: TextAlign.center,

                            style: TextStyle(
                              fontFamily: "Geologica",
                              fontSize: titleSize,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
                          ),
                        ),

                        // ==================================================
                        // NOTIFICATION ICON
                        // ==================================================

                        Align(
                          alignment: Alignment.centerRight,

                          child: Padding(
                            padding: EdgeInsets.only(
                              right: isDesktop
                                  ? 25
                                  : isTablet
                                  ? 22
                                  : 20,
                            ),

                            child: IconButton(
                              onPressed: () {
                                // TODO:
                                // Connect notification screen/API later.
                              },

                              padding: EdgeInsets.zero,

                              icon: Icon(
                                Icons.notifications_none,
                                color: const Color(0xFF1D1B20),
                                size: isDesktop
                                    ? 28
                                    : isTablet
                                    ? 34
                                    : 26,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),


                // ==================================================
                // MAP + DESTINATION PANEL
                // ==================================================

                Expanded(
                  child: Stack(
                    children: [

                      // ==================================================
// RESPONSIVE MAP AREA
// ==================================================

                      Positioned.fill(
                        child: Center(
                          child: SizedBox(
                            width: contentMaxWidth,
                            child: Stack(
                              children: [
                                GoogleMap(
                                  initialCameraPosition: CameraPosition(
                                    target: currentCenter,
                                    zoom: 16.0,
                                  ),
                                  onMapCreated: (controller) => _googleMapController = controller,
                                  onCameraMove: (position) {
                                    destinationLatitude = position.target.latitude;
                                    destinationLongitude = position.target.longitude;
                                  },
                                  onCameraIdle: () {
                                    if (destinationLatitude != null && destinationLongitude != null) {
                                      _reverseGeocode(destinationLatitude!, destinationLongitude!);
                                    }
                                  },
                                  myLocationEnabled: true,
                                  myLocationButtonEnabled: false,
                                  zoomControlsEnabled: false,
                                ),
                                // Stationary center pin (Red for destination)
                                const Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 22),
                                    child: Icon(
                                      Icons.location_pin,
                                      size: 34,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

// ==================================================
// FLOATING BACK BUTTON
// ==================================================

                      // ==================================================
                      // DESTINATION PANEL
                      // ==================================================

                      // ==================================================
// BOTTOM DESTINATION PANEL
// ==================================================

                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,

                        child: Container(
                          width: double.infinity,

                          constraints: BoxConstraints(
                            minHeight: panelHeight,
                          ),

                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            isDesktop ? 12 : 8,
                            horizontalPadding,
                            isDesktop ? 18 : 12,
                          ),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(
                                isDesktop ? 30 : 24,
                              ),
                              topRight: Radius.circular(
                                isDesktop ? 30 : 24,
                              ),
                            ),
                          ),

                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: contentMaxWidth,
                              ),

                              child: Column(
                                mainAxisSize: MainAxisSize.min,

                                children: [

                                  // ==================================================
                                  // SET YOUR DESTINATION
                                  // ==================================================

                                  Text(
                                    context.tr("Set your Destination."),

                                    textAlign: TextAlign.center,

                                    style: TextStyle(
                                      fontFamily: "InriaSerif",
                                      fontSize: isDesktop ? 20 : 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                      color: Colors.black,
                                    ),
                                  ),

                                  // ==================================================
                                  // DRAG MAP TEXT
                                  // ==================================================

                                  const SizedBox(height: 2),

                                  Text(
                                    context.tr("Drag map to set pin."),

                                    textAlign: TextAlign.center,

                                    style: TextStyle(
                                      fontFamily: "InriaSerif",
                                      fontSize: isDesktop ? 18 : 18,
                                      fontWeight: FontWeight.w400,
                                      letterSpacing: 1.0,
                                      color: Colors.black,
                                    ),
                                  ),

                                  SizedBox(
                                    height: isDesktop ? 16 : 15,
                                  ),

                                  // ==================================================
                                  // DESTINATION ADDRESS
                                  // ==================================================

                                  Container(
                                    width: double.infinity,

                                    height: isDesktop ? 48 : 48,

                                    decoration: BoxDecoration(
                                      color: const Color.fromRGBO(
                                        118,
                                        118,
                                        128,
                                        0.12,
                                      ),

                                      borderRadius: BorderRadius.circular(18),
                                    ),

                                    child: Stack(
                                      alignment: Alignment.center,

                                      children: [

                                        // LOCATION ICON
                                        Align(
                                          alignment: Alignment.centerLeft,

                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 18,
                                            ),

                                            child: Icon(
                                              Icons.location_on,
                                              color: Colors.red,
                                              size: isDesktop ? 28 : 28,
                                            ),
                                          ),
                                        ),

                                        // PICKUP ADDRESS - EXACT CENTER
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 55,
                                          ),

                                          child: Text(
                                            destinationAddress.isEmpty
                                                ? context.tr("Destination address")
                                                : (destinationAddress == "Locating drop position..."
                                                    ? context.tr(destinationAddress)
                                                    : destinationAddress),

                                            textAlign: TextAlign.center,

                                            maxLines: 1,

                                            overflow: TextOverflow.ellipsis,

                                            style: TextStyle(
                                              fontFamily: "InriaSerif",
                                              fontSize: isDesktop ? 16 : 16,
                                              fontWeight: FontWeight.w400,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // ==================================================
                                  // GAP BEFORE CONFIRM BUTTON
                                  // ==================================================

                                  const SizedBox(height: 18),

                                  // ==================================================
                                  // CONFIRM DESTINATION BUTTON
                                  // ==================================================

                                  SizedBox(
                                    height: isDesktop ? 48 : 48,

                                    width: isDesktop
                                        ? 243
                                        : isTablet
                                        ? 243
                                        : 243,

                                    child: ElevatedButton(
                                      onPressed: () {

                                        // ==================================================
                                        // TODO: API / NAVIGATION
                                        // ==================================================
                                        //
                                        // Later:
                                        //
                                        // 1. Get destination latitude
                                        // 2. Get destination longitude
                                        // 3. Get destination address
                                        // 4. Send pickup + destination data to backend
                                        // 5. Navigate to the next screen
                                        //
                                        // destinationLatitude
                                        // destinationLongitude
                                        // destinationAddress
                                        //
                                        // ==================================================
                                        final double resolvedDropLat =
                                            destinationLatitude ?? currentCenter.latitude;
                                        final double resolvedDropLng =
                                            destinationLongitude ?? currentCenter.longitude;
                                        LocationHistoryService().saveLocation(
                                          type: LocationHistoryType.drop,
                                          locationName: LocationHistoryService.deriveLocationName(
                                            destinationAddress,
                                          ),
                                          address: destinationAddress,
                                          latitude: resolvedDropLat,
                                          longitude: resolvedDropLng,
                                        );
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => BookRideScreen(
                                              pickupAddress: widget.pickupAddress ?? "Current location",
                                              pickupLatitude: widget.pickupLatitude,
                                              pickupLongitude: widget.pickupLongitude,
                                              destinationAddress: destinationAddress,
                                              destinationLatitude: resolvedDropLat,
                                              destinationLongitude: resolvedDropLng,
                                            ),
                                          ),
                                        );
                                        debugPrint(
                                          "Destination confirmed: "
                                              "$destinationAddress | "
                                              "$destinationLatitude | "
                                              "$destinationLongitude",
                                        );
                                      },

                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        const Color(0xFF3C3A3A),

                                        foregroundColor: Colors.white,

                                        elevation: 0,

                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.zero,
                                        ),
                                      ),

                                      child: Text(
                                        context.tr("Confirm Destination."),

                                        textAlign: TextAlign.center,

                                        style: TextStyle(
                                          fontFamily: "InriaSerif",
                                          fontSize: isDesktop ? 18 : 18,
                                          fontWeight: FontWeight.w400,
                                          letterSpacing: 1.2,
                                          color: Colors.white,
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

                    ],
                  ),
                ),


                // ==================================================
                // FOOTER
                // ==================================================

                // ==================================================


                Container(
                  width: double.infinity,
                  height: footerHeight,
                  color: const Color(0xFF3C3A3A),
                ),

              ],
            ),
          ),
        );
      },
    );
  }
}