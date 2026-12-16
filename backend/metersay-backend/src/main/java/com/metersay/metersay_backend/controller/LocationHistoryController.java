package com.metersay.metersay_backend.controller;

import com.metersay.metersay_backend.dto.LocationHistoryItemDto;
import com.metersay.metersay_backend.dto.SaveLocationHistoryRequest;
import com.metersay.metersay_backend.model.LocationType;
import com.metersay.metersay_backend.service.LocationHistoryService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/customer/location-history")
@RequiredArgsConstructor
public class LocationHistoryController {

    private final LocationHistoryService locationHistoryService;

    @GetMapping
    public ResponseEntity<List<LocationHistoryItemDto>> getLocationHistory(
            @RequestParam("type") LocationType type,
            @RequestParam(value = "includeRides", defaultValue = "true") boolean includeRides,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        return ResponseEntity.ok(locationHistoryService.getLocationHistory(phoneNumber, type, includeRides));
    }

    @PostMapping
    public ResponseEntity<LocationHistoryItemDto> saveLocationHistory(
            @Valid @RequestBody SaveLocationHistoryRequest request,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        return ResponseEntity.ok(locationHistoryService.saveLocationHistory(phoneNumber, request));
    }
}
