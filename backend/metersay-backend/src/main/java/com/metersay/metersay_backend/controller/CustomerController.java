package com.metersay.metersay_backend.controller;

import com.metersay.metersay_backend.dto.UserProfileResponse;
import com.metersay.metersay_backend.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.Map;

@RestController
@RequestMapping("/api/customer")
@RequiredArgsConstructor
public class CustomerController {

    private final UserService userService;

    @GetMapping("/profile")
    public ResponseEntity<UserProfileResponse> getCustomerProfile(Authentication authentication) {
        String phoneNumber = authentication.getName();
        UserProfileResponse profile = userService.getProfile(phoneNumber);
        return ResponseEntity.ok(profile);
    }

    @PostMapping(value = "/profile/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<UserProfileResponse> uploadProfilePhoto(
            @RequestParam("file") MultipartFile file,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        UserProfileResponse updated = userService.uploadCustomerProfilePhoto(phoneNumber, file);
        return ResponseEntity.ok(updated);
    }

    @PostMapping("/change-password")
    public ResponseEntity<Map<String, String>> changePassword(
            @RequestBody Map<String, String> request,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        String currentPassword = request.get("currentPassword");
        String newPassword = request.get("newPassword");

        if (currentPassword == null || newPassword == null || currentPassword.isEmpty() || newPassword.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("message", "Current password and new password are required"));
        }

        userService.changePassword(phoneNumber, currentPassword, newPassword);
        return ResponseEntity.ok(Map.of("message", "Password changed successfully"));
    }

    @GetMapping("/stats")
    public ResponseEntity<Map<String, Object>> getCustomerStats(Authentication authentication) {
        String phoneNumber = authentication.getName();
        Map<String, Object> stats = userService.getCustomerStats(phoneNumber);
        return ResponseEntity.ok(stats);
    }

    @GetMapping("/language")
    public ResponseEntity<Map<String, String>> getPreferredLanguage(Authentication authentication) {
        String phoneNumber = authentication.getName();
        UserProfileResponse profile = userService.getProfile(phoneNumber);
        return ResponseEntity.ok(Map.of(
                "preferredLanguage", profile.getPreferredLanguage() != null ? profile.getPreferredLanguage() : "en"
        ));
    }

    @PutMapping("/language")
    public ResponseEntity<Map<String, String>> updatePreferredLanguagePut(
            @RequestBody Map<String, String> request,
            Authentication authentication) {
        return savePreferredLanguage(request, authentication);
    }

    @PostMapping("/language")
    public ResponseEntity<Map<String, String>> updatePreferredLanguagePost(
            @RequestBody Map<String, String> request,
            Authentication authentication) {
        return savePreferredLanguage(request, authentication);
    }

    private ResponseEntity<Map<String, String>> savePreferredLanguage(
            Map<String, String> request,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        String language = request.get("preferredLanguage");
        if (language == null) {
            language = request.get("language");
        }
        String savedCode = userService.updatePreferredLanguage(phoneNumber, language);
        return ResponseEntity.ok(Map.of(
                "preferredLanguage", savedCode,
                "message", "Language preference updated successfully"
        ));
    }
}

