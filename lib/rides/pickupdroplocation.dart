import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/rides/pickupmaplocation.dart';
import 'package:metersay_app/rides/destinationmaplocation.dart';
import 'package:metersay_app/rides/bookride.dart';
import 'package:metersay_app/sliders/customermenu.dart';
import 'package:metersay_app/services/location_service.dart';

class PickupDropLocation extends StatefulWidget {
  final String? initialPickupAddress;
  final dynamic initialPickupLocation;

  const PickupDropLocation({
    Key? key,
    this.initialPickupAddress,
    this.initialPickupLocation,
  }) : super(key: key);

  @override
  State<PickupDropLocation> createState() => _PickupDropLocationState();
}

class _PickupDropLocationState extends State<PickupDropLocation> {
  // ============================================================
  // TEXT CONTROLLERS
  // ============================================================

  bool isMenuOpen = false;

  final TextEditingController pickupController =
  TextEditingController();

  final TextEditingController dropController =
  TextEditingController();

  // Search & coordinates state
  Timer? _searchDebounce;
  List<LocationResult> _pickupSearchResults = [];
  List<LocationResult> _dropSearchResults = [];
  bool _isSearching = false;
  double? selectedPickupLat;
  double? selectedPickupLng;
  double? selectedDropLat;
  double? selectedDropLng;

  @override
  void initState() {
    super.initState();
    if (widget.initialPickupAddress != null && widget.initialPickupAddress!.isNotEmpty) {
      pickupController.text = widget.initialPickupAddress!;
      isPickupActive = false;
    } else {
      isPickupActive = true;
    }
    if (widget.initialPickupLocation != null && widget.initialPickupLocation is LatLng) {
      selectedPickupLat = (widget.initialPickupLocation as LatLng).latitude;
      selectedPickupLng = (widget.initialPickupLocation as LatLng).longitude;
    }
  }

  // ============================================================
  // FOCUS NODES
  // ============================================================

  final FocusNode pickupFocusNode = FocusNode();

  final FocusNode dropFocusNode = FocusNode();

  // ============================================================
  // ACTIVE LOCATION
  // true  = Pickup
  // false = Drop
  // ============================================================

  bool? isPickupActive;

  // ============================================================
  // RECENT LOCATIONS
  // ============================================================

  final List<String> pickupRecentLocations = [
    "Last Recent pickup location searched",
    "Second Last Recent pickup location searched",
    "Recent pickup location searched",
    "Recent pickup location searched",
    "Recent pickup location searched",
  ];

  final List<String> dropRecentLocations = [
    "Last Recent drop location searched",
    "Second Last Recent drop location searched",
    "Recent drop location searched",
    "Recent drop location searched",
    "Recent drop location searched",
  ];

  @override
  void dispose() {
    _searchDebounce?.cancel();
    pickupController.dispose();
    dropController.dispose();

    pickupFocusNode.dispose();
    dropFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = constraints.maxWidth;

        // ======================================================
        // RESPONSIVE BREAKPOINTS
        // ======================================================

        final bool isMobile = screenWidth < 600;

        final bool isTablet =
            screenWidth >= 600 && screenWidth < 1024;

        final bool isDesktop = screenWidth >= 1024;

        // ======================================================
        // RESPONSIVE SIZES
        // ======================================================

        final double horizontalPadding =
        isDesktop
            ? 40
            : isTablet
            ? 32
            : 20;

        final double headerHeight =
        isDesktop ? 80 : 80;

        final double footerHeight =
        isDesktop ? 80 : 80;

        final double contentMaxWidth =
        isDesktop
            ? 500
            : isTablet
            ? 480
            : screenWidth;

        final double titleSize =
        isDesktop ? 28 : 20;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            Navigator.pop(context, {
              'pickupAddress': pickupController.text,
              'pickupLat': selectedPickupLat,
              'pickupLng': selectedPickupLng,
            });
          },
          child: Scaffold(
            backgroundColor: Colors.white,

          // Keeps header/footer in their positions
          // when the keyboard opens.
          resizeToAvoidBottomInset: false,

          body: Stack(
            children: [

           SafeArea(
            child: Column(
              children: [

                // ==================================================
                // HEADER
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
                        // Menu Icon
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
                                setState(() {
                                  isMenuOpen = true;
                                });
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
                // BODY
                // ==================================================
                SizedBox(
                  height: isDesktop ? 25 : 5,
                ),

                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,

                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: isDesktop ? 25 : 18,
                    ),

                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: contentMaxWidth,
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,

                          children: [

                            // ==================================================
                            // PICKUP TITLE + BACK BUTTON
                            // ==================================================

                            SizedBox(
                              height: isDesktop ? 90 : 10,

                              child: Stack(
                                alignment: Alignment.center,

                                children: [

                                  // Back button


                                  // Pickup title

                                ],
                              ),
                            ),

                            SizedBox(
                              height: isDesktop ? 25 : 15,
                            ),

                            // ==================================================
// SMALLER PICKUP + DROP LOCATION BOX
// ==================================================

                            Container(
                              width: double.infinity,

                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFB3B3B3),
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),

                              child: Column(
                                children: [

                                  // ==================================================
                                  // PICKUP FIELD
                                  // ==================================================

                                  SizedBox(
                                    height: isDesktop ? 55 : 55,

                                    child: InkWell(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),

                                      onTap: () {
                                        setState(() {
                                          isPickupActive = true;
                                        });

                                        pickupFocusNode.requestFocus();
                                      },

                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),

                                        child: Row(
                                          children: [

                                            Icon(
                                              Icons.location_on,
                                              color: Colors.green,
                                              size: isDesktop ? 27 : 27,
                                            ),

                                            const SizedBox(width: 12),

                                            Expanded(
                                              child: TextField(
                                                controller: pickupController,
                                                focusNode: pickupFocusNode,

                                                onTap: () {
                                                  setState(() {
                                                    isPickupActive = true;
                                                  });
                                                },

                                                onChanged: (value) {
                                                  setState(() {
                                                    isPickupActive = true;
                                                  });
                                                  _searchDebounce?.cancel();
                                                  if (value.trim().length >= 3) {
                                                    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
                                                      setState(() => _isSearching = true);
                                                      final results = await LocationService.searchLocations(value.trim());
                                                      if (mounted) {
                                                        setState(() {
                                                          _pickupSearchResults = results;
                                                          _isSearching = false;
                                                        });
                                                      }
                                                    });
                                                  } else {
                                                    setState(() {
                                                      _pickupSearchResults = [];
                                                    });
                                                  }
                                                },

                                                decoration: InputDecoration(
                                                  hintText: context.tr("Pickup location"),
                                                  border: InputBorder.none,
                                                  isCollapsed: true,
                                                ),

                                                style: TextStyle(
                                                  fontFamily: "InriaSerif",
                                                  fontSize: isDesktop ? 16 : 16,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // ==================================================
                                  // DASHED DIVIDER
                                  // ==================================================

                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),

                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        return Row(
                                          children: List.generate(
                                            (constraints.maxWidth / 14).floor(),
                                                (index) {
                                              return Expanded(
                                                child: Container(
                                                  height: 1,

                                                  margin: const EdgeInsets.symmetric(
                                                    horizontal: 2,
                                                  ),

                                                  color: Colors.black,
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),

                                  // ==================================================
                                  // DROP FIELD
                                  // ==================================================

                                  SizedBox(
                                    height: isDesktop ? 55 : 55,

                                    child: InkWell(
                                      borderRadius: const BorderRadius.vertical(
                                        bottom: Radius.circular(20),
                                      ),

                                      onTap: () {
                                        setState(() {
                                          isPickupActive = false;
                                        });

                                        dropFocusNode.requestFocus();
                                      },

                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),

                                        child: Row(
                                          children: [

                                            Icon(
                                              Icons.location_on_outlined,
                                              color: Colors.red,
                                              size: isDesktop ? 27 : 27,
                                            ),

                                            const SizedBox(width: 12),

                                            Expanded(
                                              child: TextField(
                                                controller: dropController,
                                                focusNode: dropFocusNode,

                                                onTap: () {
                                                  setState(() {
                                                    isPickupActive = false;
                                                  });
                                                },

                                                onChanged: (value) {
                                                  setState(() {
                                                    isPickupActive = false;
                                                  });
                                                  _searchDebounce?.cancel();
                                                  if (value.trim().length >= 3) {
                                                    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
                                                      setState(() => _isSearching = true);
                                                      final results = await LocationService.searchLocations(value.trim());
                                                      if (mounted) {
                                                        setState(() {
                                                          _dropSearchResults = results;
                                                          _isSearching = false;
                                                        });
                                                      }
                                                    });
                                                  } else {
                                                    setState(() {
                                                      _dropSearchResults = [];
                                                    });
                                                  }
                                                },

                                                decoration: InputDecoration(
                                                  hintText: context.tr("Drop location"),
                                                  border: InputBorder.none,
                                                  isCollapsed: true,
                                                ),

                                                style: TextStyle(
                                                  fontFamily: "InriaSerif",
                                                  fontSize: isDesktop ? 16 : 16,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // ==================================================
                            // SELECT ON MAP
                            // ==================================================

                            Align(
                              alignment: Alignment.centerLeft,

                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 22,
                                  left: 15,
                                ),

                                child: OutlinedButton(
                                  onPressed: () {
                                    if (isPickupActive == true) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PickupMapScreen(
                                            initialAddress: pickupController.text,
                                            initialLocation: widget.initialPickupLocation,
                                          ),
                                        ),
                                      ).then((result) {
                                        if (result is Map) {
                                          setState(() {
                                            if (result['address'] != null) {
                                              pickupController.text = result['address'];
                                            }
                                            if (result['lat'] != null) {
                                              selectedPickupLat = result['lat'];
                                            }
                                            if (result['lng'] != null) {
                                              selectedPickupLng = result['lng'];
                                            }
                                            _pickupSearchResults = [];
                                            isPickupActive = false;
                                          });

                                          WidgetsBinding.instance.addPostFrameCallback((_) {
                                            if (mounted) {
                                              dropFocusNode.requestFocus();
                                            }
                                          });
                                        }
                                      });
                                    } else if (isPickupActive == false) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => DestinationMapScreen(
                                            pickupAddress: pickupController.text,
                                            pickupLatitude: selectedPickupLat,
                                            pickupLongitude: selectedPickupLng,
                                            initialDropAddress: dropController.text,
                                            initialDropLatitude: selectedDropLat,
                                            initialDropLongitude: selectedDropLng,
                                          ),
                                        ),
                                      ).then((result) {
                                        if (result is Map) {
                                          setState(() {
                                            if (result['address'] != null) dropController.text = result['address'];
                                            if (result['lat'] != null) selectedDropLat = result['lat'];
                                            if (result['lng'] != null) selectedDropLng = result['lng'];
                                            _dropSearchResults = [];
                                          });
                                        }
                                      });
                                    } else {
                                      // Nothing selected → do nothing
                                      }
                                      },

                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.black,
                                    side: const BorderSide(
                                      color: Color(0xFFB3B3B3),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: isDesktop ? 12 : 7,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),

                                  child: Text(
                                    context.tr("Select on map"),
                                    style: TextStyle(
                                      fontFamily: "InriaSerif",
                                      fontSize: isDesktop ? 14 : 14,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // ==================================================
                            // SPACE BEFORE RECENT LOCATIONS
                            // ==================================================

                            SizedBox(
                              height: isDesktop ? 14 : 6,
                            ),


                            // ==================================================
                            // RECENT LOCATION / SEARCH RESULTS LIST
                            // ==================================================

                            if (_isSearching)
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFFFD329),
                                  ),
                                ),
                              )
                            else if (isPickupActive == true && _pickupSearchResults.isNotEmpty)
                              ..._pickupSearchResults.map(
                                (result) {
                                  return _searchResultTile(
                                    result: result,
                                    isDesktop: isDesktop,
                                    onTap: () {
                                      setState(() {
                                        pickupController.text = result.shortName;
                                        selectedPickupLat = result.latitude;
                                        selectedPickupLng = result.longitude;
                                        _pickupSearchResults = [];
                                        isPickupActive = false;
                                      });
                                      dropFocusNode.requestFocus();
                                    },
                                  );
                                },
                              )
                            else if (isPickupActive == false && _dropSearchResults.isNotEmpty)
                              ..._dropSearchResults.map(
                                (result) {
                                  return _searchResultTile(
                                    result: result,
                                    isDesktop: isDesktop,
                                    onTap: () {
                                      setState(() {
                                        dropController.text = result.shortName;
                                        selectedDropLat = result.latitude;
                                        selectedDropLng = result.longitude;
                                        _dropSearchResults = [];
                                      });
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => BookRideScreen(
                                            pickupAddress: pickupController.text.isNotEmpty
                                                ? pickupController.text
                                                : "Current location",
                                            pickupLatitude: selectedPickupLat,
                                            pickupLongitude: selectedPickupLng,
                                            destinationAddress: dropController.text,
                                            destinationLatitude: selectedDropLat,
                                            destinationLongitude: selectedDropLng,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              )
                            else
                              ...(
                                  isPickupActive == true
                                      ? pickupRecentLocations
                                      : isPickupActive == false
                                      ? dropRecentLocations
                                      : <String>[]
                              ).map(
                                    (location) {

                                  return _recentLocationTile(
                                    location: location,
                                    isDesktop: isDesktop,
                                  );
                                },
                              ),

                            const SizedBox(height: 25),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),


                // ==================================================
                // FOOTER
                // ==================================================

                // ==================================================

                Container(
                  width: double.infinity,

                  height: footerHeight,

                  decoration: const BoxDecoration(
                    color: Color(0xFF3C3A3A),
                  ),
                ),

              ],
            ),
          ),
              // ============================================================
              // CUSTOMER MENU SLIDER
              // ============================================================

              if (isMenuOpen)
                CustomerMenuScreen(
                  onClose: () {
                    setState(() {
                      isMenuOpen = false;
                    });
                  },
                ),
            ],
        ),
        ),
        );
      },
    );
  }

  // ============================================================
// RECENT LOCATION TILE
// ============================================================

  Widget _recentLocationTile({
    required String location,
    required bool isDesktop,
  }) {
    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(
        bottom: 2,
      ),

      child: Column(
        children: [

          SizedBox(
            height: isDesktop ? 48 : 48,

            child: Row(
              children: [

                // ==================================================
                // CLOCK ICON
                // ==================================================

                Padding(
                  padding: const EdgeInsets.only(
                    left: 5,
                    right: 12,
                  ),

                  child: Icon(
                    Icons.access_time,
                    color: const Color(0xFFB3B3B3),
                    size: isDesktop ? 22 : 22,
                  ),
                ),

                // ==================================================
                // LOCATION TEXT
                // ==================================================

                Expanded(
                  child: Text(
                    location,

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

                const SizedBox(width: 8),
              ],
            ),
          ),

          // ======================================================
          // DASHED DIVIDER
          // ======================================================

          Padding(
            padding: const EdgeInsets.only(
              left: 20,
            ),

            child: LayoutBuilder(
              builder: (context, constraints) {

                return Row(
                  children: List.generate(
                    (constraints.maxWidth / 12).floor(),

                        (index) {
                      return Expanded(
                        child: Container(
                          height: 1,

                          margin: const EdgeInsets.symmetric(
                            horizontal: 2,
                          ),

                          color: const Color(0xFFB3B3B3),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH RESULT TILE
  // ============================================================

  Widget _searchResultTile({
    required LocationResult result,
    required bool isDesktop,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 2),
        child: Column(
          children: [
            SizedBox(
              height: isDesktop ? 54 : 50,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 5, right: 12),
                    child: Icon(
                      Icons.location_on_outlined,
                      color: const Color(0xFFFFD329),
                      size: isDesktop ? 24 : 22,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.shortName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: "InriaSerif",
                            fontSize: isDesktop ? 16 : 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          result.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: "InriaSerif",
                            fontSize: isDesktop ? 12 : 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF0F0F0)),
          ],
        ),
      ),
    );
  }
}