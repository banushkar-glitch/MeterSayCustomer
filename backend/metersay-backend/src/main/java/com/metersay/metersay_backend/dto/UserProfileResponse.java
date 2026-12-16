package com.metersay.metersay_backend.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserProfileResponse {
    private Long id;
    private String name;
    private String phoneNumber;
    private String role;
    private String preferredLanguage;
    private String profilePhotoUrl;
    private LocalDateTime createdAt;
}

