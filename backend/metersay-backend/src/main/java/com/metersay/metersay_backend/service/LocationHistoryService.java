package com.metersay.metersay_backend.service;

import com.metersay.metersay_backend.dto.LocationHistoryItemDto;
import com.metersay.metersay_backend.dto.SaveLocationHistoryRequest;
import com.metersay.metersay_backend.exception.BadRequestException;
import com.metersay.metersay_backend.model.LocationSearchHistory;
import com.metersay.metersay_backend.model.LocationType;
import com.metersay.metersay_backend.model.Ride;
import com.metersay.metersay_backend.model.RideStatus;
import com.metersay.metersay_backend.model.User;
import com.metersay.metersay_backend.repository.LocationSearchHistoryRepository;
import com.metersay.metersay_backend.repository.RideRepository;
import com.metersay.metersay_backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class LocationHistoryService {

    private static final int MAX_HISTORY_ITEMS = 15;
    private static final double DEDUPE_DISTANCE_METERS = 50.0;
    private static final Set<String> PLACEHOLDER_ADDRESSES = Set.of(
            "current location",
            "locating pickup point...",
            "fetching address...",
            "locating drop position...",
            "drop off location",
            "pickup address",
            "destination address"
    );

    private final LocationSearchHistoryRepository historyRepository;
    private final RideRepository rideRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public List<LocationHistoryItemDto> getLocationHistory(String customerPhoneNumber, LocationType type) {
        return getLocationHistory(customerPhoneNumber, type, true);
    }

    @Transactional(readOnly = true)
    public List<LocationHistoryItemDto> getLocationHistory(
            String customerPhoneNumber,
            LocationType type,
            boolean includeRides) {
        if (type == null) {
            throw new BadRequestException("Location type (PICKUP or DROP) is required");
        }

        User customer = userRepository.findByPhoneNumber(customerPhoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + customerPhoneNumber));

        List<HistoryCandidate> candidates = new ArrayList<>();

        List<LocationSearchHistory> searchEntries =
                historyRepository.findTop30ByCustomerAndLocationTypeOrderByLastSearchedAtDesc(customer, type);
        for (LocationSearchHistory entry : searchEntries) {
            if (!isValidLocation(entry.getAddress(), entry.getLatitude(), entry.getLongitude())) {
                continue;
            }
            String trimmedAddress = entry.getAddress().trim();
            String name = deriveLocationName(entry.getLocationName(), trimmedAddress);
            candidates.add(new HistoryCandidate(
                    entry.getId(),
                    type,
                    name,
                    trimmedAddress,
                    entry.getLatitude(),
                    entry.getLongitude(),
                    false,
                    true,
                    entry.getLastSearchedAt()
            ));
        }

        if (includeRides) {
            List<Ride> completedRides = rideRepository
                    .findByCustomerAndStatusOrderByCompletedAtDescCreatedAtDesc(customer, RideStatus.RIDE_COMPLETED);
            for (Ride ride : completedRides) {
                if (ride.getStatus() != RideStatus.RIDE_COMPLETED) {
                    continue;
                }
                String rawAddress = (type == LocationType.PICKUP)
                        ? ride.getPickupAddress()
                        : ride.getDropAddress();
                Double lat = (type == LocationType.PICKUP)
                        ? ride.getPickupLatitude()
                        : ride.getDropLatitude();
                Double lng = (type == LocationType.PICKUP)
                        ? ride.getPickupLongitude()
                        : ride.getDropLongitude();

                if (!isValidLocation(rawAddress, lat, lng)) {
                    continue;
                }
                String trimmedAddress = rawAddress.trim();
                String name = deriveLocationName(null, trimmedAddress);
                LocalDateTime usedAt = ride.getCompletedAt() != null
                        ? ride.getCompletedAt()
                        : ride.getCreatedAt();
                candidates.add(new HistoryCandidate(
                        null,
                        type,
                        name,
                        trimmedAddress,
                        lat,
                        lng,
                        true,
                        false,
                        usedAt
                ));
            }
        }

        candidates.sort(
                Comparator.comparing(
                        (HistoryCandidate c) -> c.lastUsedAt,
                        Comparator.nullsLast(Comparator.reverseOrder())
                )
        );

        List<HistoryCandidate> deduped = new ArrayList<>();
        for (HistoryCandidate candidate : candidates) {
            HistoryCandidate existing = findMatchingCandidate(deduped, candidate);
            if (existing != null) {
                existing.fromPreviousRide = existing.fromPreviousRide || candidate.fromPreviousRide;
                existing.fromSearchHistory = existing.fromSearchHistory || candidate.fromSearchHistory;
                // Keep the richer address if the newer entry only saved a short name
                if (candidate.address.length() > existing.address.length()
                        && normalize(candidate.address).contains(normalize(existing.locationName))) {
                    existing.address = candidate.address;
                }
            } else {
                deduped.add(candidate);
                if (deduped.size() >= MAX_HISTORY_ITEMS) {
                    break;
                }
            }
        }

        List<LocationHistoryItemDto> result = new ArrayList<>(deduped.size());
        for (HistoryCandidate item : deduped) {
            String source = (item.fromPreviousRide && item.fromSearchHistory)
                    ? "BOTH"
                    : (item.fromPreviousRide ? "RIDE" : "SEARCH");
            result.add(LocationHistoryItemDto.builder()
                    .id(item.id)
                    .type(item.type)
                    .locationName(item.locationName)
                    .address(item.address)
                    .latitude(item.latitude)
                    .longitude(item.longitude)
                    .source(source)
                    .fromPreviousRide(item.fromPreviousRide)
                    .lastUsedAt(item.lastUsedAt)
                    .build());
        }
        return result;
    }

    @Transactional
    public LocationHistoryItemDto saveLocationHistory(String customerPhoneNumber, SaveLocationHistoryRequest request) {
        if (request == null || request.getType() == null) {
            throw new BadRequestException("Location type is required");
        }
        if (!isValidLocation(request.getAddress(), request.getLatitude(), request.getLongitude())) {
            throw new BadRequestException("Valid location address and coordinates are required");
        }

        User customer = userRepository.findByPhoneNumber(customerPhoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + customerPhoneNumber));

        String trimmedAddress = truncate(request.getAddress().trim(), 500);
        String resolvedName = truncate(deriveLocationName(request.getLocationName(), trimmedAddress), 255);
        LocalDateTime now = LocalDateTime.now();

        List<LocationSearchHistory> existingRows =
                historyRepository.findByCustomerAndLocationTypeOrderByLastSearchedAtDesc(customer, request.getType());

        LocationSearchHistory primaryMatch = null;
        List<LocationSearchHistory> duplicatesToDelete = new ArrayList<>();

        for (LocationSearchHistory row : existingRows) {
            if (isSameLocation(
                    row.getLocationName(), row.getAddress(), row.getLatitude(), row.getLongitude(),
                    resolvedName, trimmedAddress, request.getLatitude(), request.getLongitude())) {
                if (primaryMatch == null) {
                    primaryMatch = row;
                } else {
                    duplicatesToDelete.add(row);
                }
            }
        }

        if (!duplicatesToDelete.isEmpty()) {
            historyRepository.deleteAll(duplicatesToDelete);
        }

        LocationSearchHistory entity;
        if (primaryMatch != null) {
            primaryMatch.setLocationName(resolvedName);
            primaryMatch.setAddress(trimmedAddress);
            primaryMatch.setLatitude(request.getLatitude());
            primaryMatch.setLongitude(request.getLongitude());
            primaryMatch.setLastSearchedAt(now);
            entity = historyRepository.save(primaryMatch);
        } else {
            entity = historyRepository.save(LocationSearchHistory.builder()
                    .customer(customer)
                    .locationType(request.getType())
                    .locationName(resolvedName)
                    .address(trimmedAddress)
                    .latitude(request.getLatitude())
                    .longitude(request.getLongitude())
                    .lastSearchedAt(now)
                    .build());
        }

        return LocationHistoryItemDto.builder()
                .id(entity.getId())
                .type(entity.getLocationType())
                .locationName(entity.getLocationName())
                .address(entity.getAddress())
                .latitude(entity.getLatitude())
                .longitude(entity.getLongitude())
                .source("SEARCH")
                .fromPreviousRide(false)
                .lastUsedAt(entity.getLastSearchedAt())
                .build();
    }

    private HistoryCandidate findMatchingCandidate(List<HistoryCandidate> list, HistoryCandidate target) {
        for (HistoryCandidate existing : list) {
            if (isSameLocation(
                    existing.locationName, existing.address, existing.latitude, existing.longitude,
                    target.locationName, target.address, target.latitude, target.longitude)) {
                return existing;
            }
        }
        return null;
    }

    private boolean isSameLocation(
            String nameA, String addrA, Double latA, Double lngA,
            String nameB, String addrB, Double latB, Double lngB) {
        String normAddrA = normalize(addrA);
        String normAddrB = normalize(addrB);
        if (!normAddrA.isEmpty() && normAddrA.equals(normAddrB)) {
            return true;
        }
        if (latA != null && lngA != null && latB != null && lngB != null
                && !(latA == 0.0 && lngA == 0.0) && !(latB == 0.0 && lngB == 0.0)) {
            if (calculateDistanceMeters(latA, lngA, latB, lngB) <= DEDUPE_DISTANCE_METERS) {
                return true;
            }
        }
        return false;
    }

    private boolean isValidLocation(String address, Double latitude, Double longitude) {
        if (address == null || address.trim().isEmpty()) {
            return false;
        }
        if (latitude == null || longitude == null || !Double.isFinite(latitude) || !Double.isFinite(longitude)) {
            return false;
        }
        if (latitude == 0.0 && longitude == 0.0) {
            return false;
        }
        return !PLACEHOLDER_ADDRESSES.contains(normalize(address));
    }

    private String deriveLocationName(String explicitName, String address) {
        if (explicitName != null && !explicitName.trim().isEmpty()) {
            return explicitName.trim();
        }
        String trimmed = address == null ? "" : address.trim();
        String[] parts = trimmed.split(",");
        if (parts.length >= 3) {
            return parts[0].trim() + ", " + parts[1].trim();
        }
        return trimmed;
    }

    private String normalize(String value) {
        if (value == null) {
            return "";
        }
        return value.trim().toLowerCase().replaceAll("\\s+", " ");
    }

    private String truncate(String value, int maxLen) {
        if (value == null || value.length() <= maxLen) {
            return value;
        }
        return value.substring(0, maxLen);
    }

    private double calculateDistanceMeters(double lat1, double lon1, double lat2, double lon2) {
        final int earthRadiusMeters = 6371000;
        double latDistance = Math.toRadians(lat2 - lat1);
        double lonDistance = Math.toRadians(lon2 - lon1);
        double a = Math.sin(latDistance / 2) * Math.sin(latDistance / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDistance / 2) * Math.sin(lonDistance / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return earthRadiusMeters * c;
    }

    private static final class HistoryCandidate {
        final Long id;
        final LocationType type;
        final String locationName;
        String address;
        final Double latitude;
        final Double longitude;
        boolean fromPreviousRide;
        boolean fromSearchHistory;
        final LocalDateTime lastUsedAt;

        HistoryCandidate(
                Long id,
                LocationType type,
                String locationName,
                String address,
                Double latitude,
                Double longitude,
                boolean fromPreviousRide,
                boolean fromSearchHistory,
                LocalDateTime lastUsedAt) {
            this.id = id;
            this.type = type;
            this.locationName = locationName;
            this.address = address;
            this.latitude = latitude;
            this.longitude = longitude;
            this.fromPreviousRide = fromPreviousRide;
            this.fromSearchHistory = fromSearchHistory;
            this.lastUsedAt = lastUsedAt;
        }
    }
}
