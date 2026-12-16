package com.metersay.metersay_backend.dto;

import com.metersay.metersay_backend.model.LocationType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LocationHistoryItemDto {

    private Long id;
    private LocationType type;
    private String locationName;
    private String address;
    private Double latitude;
    private Double longitude;
    private String source;
    private boolean fromPreviousRide;
    private LocalDateTime lastUsedAt;
}
