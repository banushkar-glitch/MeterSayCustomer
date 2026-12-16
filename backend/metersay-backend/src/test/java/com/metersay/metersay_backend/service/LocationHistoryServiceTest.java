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
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class LocationHistoryServiceTest {

    @Mock
    private LocationSearchHistoryRepository historyRepository;

    @Mock
    private RideRepository rideRepository;

    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private LocationHistoryService locationHistoryService;

    private User customer;

    @BeforeEach
    void setUp() {
        customer = User.builder()
                .id(1L)
                .name("Test Customer")
                .phoneNumber("9999999999")
                .password("encoded")
                .build();
    }

    @Test
    void getLocationHistory_combinesSearchAndCompletedRidesWithProximityDedupeAndLatestUsageOrder() {
        when(userRepository.findByPhoneNumber("9999999999")).thenReturn(Optional.of(customer));

        LocalDateTime now = LocalDateTime.now();

        LocationSearchHistory searchPickupNew = LocationSearchHistory.builder()
                .id(10L)
                .customer(customer)
                .locationType(LocationType.PICKUP)
                .locationName("Swargate, Pune")
                .address("Swargate Bus Stand, Pune, Maharashtra")
                .latitude(18.5018)
                .longitude(73.8636)
                .lastSearchedAt(now.minusMinutes(5))
                .build();

        // Older search with slightly shorter formatted address, within 20m of completed ride pickup
        LocationSearchHistory searchPickupOldNearby = LocationSearchHistory.builder()
                .id(11L)
                .customer(customer)
                .locationType(LocationType.PICKUP)
                .locationName("Kothrud, Pune")
                .address("Kothrud, Pune")
                .latitude(18.50745)
                .longitude(73.80775)
                .lastSearchedAt(now.minusHours(5))
                .build();

        Ride completedRecentRide = Ride.builder()
                .id(100L)
                .customer(customer)
                .status(RideStatus.RIDE_COMPLETED)
                .pickupAddress("Kothrud Depot, Paud Road, Pune, Maharashtra")
                .pickupLatitude(18.5074)
                .pickupLongitude(73.8077)
                .dropAddress("Hinjewadi Phase 1, Pune, Maharashtra")
                .dropLatitude(18.5913)
                .dropLongitude(73.7389)
                .createdAt(now.minusHours(2))
                .completedAt(now.minusMinutes(30))
                .build();

        Ride completedOlderRide = Ride.builder()
                .id(99L)
                .customer(customer)
                .status(RideStatus.RIDE_COMPLETED)
                .pickupAddress("Shivajinagar, Pune, Maharashtra")
                .pickupLatitude(18.5308)
                .pickupLongitude(73.8475)
                .dropAddress("Pune Railway Station, Pune, Maharashtra")
                .dropLatitude(18.5289)
                .dropLongitude(73.8744)
                .createdAt(now.minusDays(2))
                .completedAt(now.minusDays(1))
                .build();

        when(historyRepository.findTop30ByCustomerAndLocationTypeOrderByLastSearchedAtDesc(customer, LocationType.PICKUP))
                .thenReturn(List.of(searchPickupNew, searchPickupOldNearby));
        when(rideRepository.findByCustomerAndStatusOrderByCompletedAtDescCreatedAtDesc(customer, RideStatus.RIDE_COMPLETED))
                .thenReturn(List.of(completedRecentRide, completedOlderRide));

        List<LocationHistoryItemDto> pickupHistory =
                locationHistoryService.getLocationHistory("9999999999", LocationType.PICKUP);

        assertEquals(3, pickupHistory.size());
        assertEquals("Swargate, Pune", pickupHistory.get(0).getLocationName());
        assertFalse(pickupHistory.get(0).isFromPreviousRide());

        // Proximity-deduped item keeps latest completedAt usage date and complete address
        assertEquals("Kothrud Depot, Paud Road, Pune, Maharashtra", pickupHistory.get(1).getAddress());
        assertEquals(completedRecentRide.getCompletedAt(), pickupHistory.get(1).getLastUsedAt());
        assertTrue(pickupHistory.get(1).isFromPreviousRide());
        assertEquals("BOTH", pickupHistory.get(1).getSource());

        assertEquals("Shivajinagar, Pune, Maharashtra", pickupHistory.get(2).getAddress());
        assertTrue(pickupHistory.get(2).isFromPreviousRide());
        assertEquals("RIDE", pickupHistory.get(2).getSource());

        // includeRides=false returns search-only history
        List<LocationHistoryItemDto> searchOnly =
                locationHistoryService.getLocationHistory("9999999999", LocationType.PICKUP, false);
        assertEquals(2, searchOnly.size());
        assertFalse(searchOnly.stream().anyMatch(LocationHistoryItemDto::isFromPreviousRide));

        // DROP history remains completely separate
        when(historyRepository.findTop30ByCustomerAndLocationTypeOrderByLastSearchedAtDesc(customer, LocationType.DROP))
                .thenReturn(List.of());
        List<LocationHistoryItemDto> dropHistory =
                locationHistoryService.getLocationHistory("9999999999", LocationType.DROP);

        assertEquals(2, dropHistory.size());
        assertEquals("Hinjewadi Phase 1, Pune, Maharashtra", dropHistory.get(0).getAddress());
        assertEquals("Pune Railway Station, Pune, Maharashtra", dropHistory.get(1).getAddress());
    }

    @Test
    void saveLocationHistory_updatesExistingDuplicateInsteadOfCreatingNewRow() {
        when(userRepository.findByPhoneNumber("9999999999")).thenReturn(Optional.of(customer));

        LocationSearchHistory existing = LocationSearchHistory.builder()
                .id(42L)
                .customer(customer)
                .locationType(LocationType.DROP)
                .locationName("FC Road, Pune")
                .address("FC Road, Shivajinagar, Pune")
                .latitude(18.5236)
                .longitude(73.8415)
                .lastSearchedAt(LocalDateTime.now().minusDays(2))
                .build();

        when(historyRepository.findByCustomerAndLocationTypeOrderByLastSearchedAtDesc(customer, LocationType.DROP))
                .thenReturn(List.of(existing));
        when(historyRepository.save(any(LocationSearchHistory.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        SaveLocationHistoryRequest request = SaveLocationHistoryRequest.builder()
                .type(LocationType.DROP)
                .locationName("FC Road, Pune")
                .address("FC Road, Shivajinagar, Pune")
                .latitude(18.5236)
                .longitude(73.8415)
                .build();

        LocationHistoryItemDto saved = locationHistoryService.saveLocationHistory("9999999999", request);

        ArgumentCaptor<LocationSearchHistory> captor = ArgumentCaptor.forClass(LocationSearchHistory.class);
        verify(historyRepository).save(captor.capture());
        assertEquals(42L, captor.getValue().getId());
        assertEquals("FC Road, Pune", saved.getLocationName());
        assertEquals(LocationType.DROP, saved.getType());
    }

    @Test
    void saveLocationHistory_rejectsPlaceholderAddress() {
        SaveLocationHistoryRequest request = SaveLocationHistoryRequest.builder()
                .type(LocationType.PICKUP)
                .locationName("Locating pickup point...")
                .address("Locating pickup point...")
                .latitude(18.5204)
                .longitude(73.8567)
                .build();

        assertThrows(BadRequestException.class,
                () -> locationHistoryService.saveLocationHistory("9999999999", request));
    }
}
