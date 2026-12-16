package com.metersay.metersay_backend.service;

import com.metersay.metersay_backend.dto.UserProfileResponse;
import com.metersay.metersay_backend.exception.BadRequestException;
import com.metersay.metersay_backend.exception.ResourceNotFoundException;
import com.metersay.metersay_backend.model.Ride;
import com.metersay.metersay_backend.model.RideStatus;
import com.metersay.metersay_backend.model.Role;
import com.metersay.metersay_backend.model.User;
import com.metersay.metersay_backend.repository.RideRepository;
import com.metersay.metersay_backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class UserService {

    private static final long MAX_PHOTO_SIZE_BYTES = 5L * 1024L * 1024L;
    private static final Set<String> ALLOWED_EXTENSIONS = Set.of("jpg", "jpeg", "png", "webp");
    private static final String PROFILE_PHOTOS_PREFIX = "/uploads/profile-photos/";

    private final UserRepository userRepository;
    private final RideRepository rideRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.upload.dir:D:/MeterSayCustomer/uploads}")
    private String uploadDir;

    public static String normalizeLanguageCode(String language) {
        if (language == null) {
            return "en";
        }
        String normalized = language.trim().toLowerCase();
        if (normalized.equals("hi") || normalized.equals("hindi") || normalized.equals("हिंदी") || normalized.equals("हिन्दी")) {
            return "hi";
        }
        if (normalized.equals("mr") || normalized.equals("marathi") || normalized.equals("मराठी")) {
            return "mr";
        }
        return "en";
    }

    public UserProfileResponse getProfile(String phoneNumber) {
        User user = userRepository.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + phoneNumber));

        return toProfileResponse(user);
    }

    public UserProfileResponse uploadCustomerProfilePhoto(String phoneNumber, MultipartFile file) {
        User user = userRepository.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + phoneNumber));
        return saveUserProfilePhoto(user, file);
    }

    public UserProfileResponse uploadDriverProfilePhoto(Long driverId, MultipartFile file) {
        User driver = userRepository.findById(driverId)
                .orElseThrow(() -> new ResourceNotFoundException("Driver not found with id: " + driverId));
        if (driver.getRole() != Role.DRIVER) {
            throw new BadRequestException("User with id " + driverId + " is not a DRIVER");
        }
        return saveUserProfilePhoto(driver, file);
    }

    private UserProfileResponse saveUserProfilePhoto(User user, MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new BadRequestException("Profile photo file is required");
        }
        if (file.getSize() > MAX_PHOTO_SIZE_BYTES) {
            throw new BadRequestException("Profile photo size must be 5 MB or less");
        }

        String extension = resolveImageExtension(file);
        Path photoDir = Paths.get(uploadDir, "profile-photos").toAbsolutePath().normalize();
        String filename = "user_" + user.getId() + "_" + UUID.randomUUID() + "." + extension;
        Path targetPath = photoDir.resolve(filename).normalize();

        try {
            Files.createDirectories(photoDir);
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            throw new RuntimeException("Failed to store profile photo", e);
        }

        deleteOldLocalPhoto(user.getProfilePhotoUrl(), photoDir);

        user.setProfilePhotoUrl(PROFILE_PHOTOS_PREFIX + filename);
        User savedUser = userRepository.save(user);
        return toProfileResponse(savedUser);
    }

    private String resolveImageExtension(MultipartFile file) {
        String originalFilename = file.getOriginalFilename();
        String ext = "";
        if (originalFilename != null && originalFilename.contains(".")) {
            ext = originalFilename.substring(originalFilename.lastIndexOf('.') + 1).trim().toLowerCase();
        }
        if (ALLOWED_EXTENSIONS.contains(ext)) {
            return ext;
        }

        String contentType = file.getContentType() != null ? file.getContentType().trim().toLowerCase() : "";
        return switch (contentType) {
            case "image/jpeg", "image/jpg" -> "jpg";
            case "image/png" -> "png";
            case "image/webp" -> "webp";
            default -> throw new BadRequestException("Only JPG, JPEG, PNG, and WEBP images are supported");
        };
    }

    private void deleteOldLocalPhoto(String existingUrl, Path photoDir) {
        if (existingUrl == null || !existingUrl.startsWith(PROFILE_PHOTOS_PREFIX)) {
            return;
        }
        String oldFilename = existingUrl.substring(PROFILE_PHOTOS_PREFIX.length());
        if (oldFilename.isBlank() || oldFilename.contains("..") || oldFilename.contains("/") || oldFilename.contains("\\")) {
            return;
        }
        try {
            Files.deleteIfExists(photoDir.resolve(oldFilename).normalize());
        } catch (IOException ignored) {
        }
    }

    private UserProfileResponse toProfileResponse(User user) {
        return UserProfileResponse.builder()
                .id(user.getId())
                .name(user.getName())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole().name())
                .preferredLanguage(normalizeLanguageCode(user.getPreferredLanguage()))
                .profilePhotoUrl(user.getProfilePhotoUrl())
                .createdAt(user.getCreatedAt())
                .build();
    }

    public String updatePreferredLanguage(String phoneNumber, String language) {
        if (language == null || language.trim().isEmpty()) {
            throw new BadRequestException("Language is required");
        }
        String lower = language.trim().toLowerCase();
        if (!lower.equals("en") && !lower.equals("english")
                && !lower.equals("hi") && !lower.equals("hindi") && !lower.equals("हिंदी") && !lower.equals("हिन्दी")
                && !lower.equals("mr") && !lower.equals("marathi") && !lower.equals("मराठी")) {
            throw new BadRequestException("Unsupported language. Supported languages: English (en), Hindi (hi), Marathi (mr)");
        }

        String code = normalizeLanguageCode(language);
        User user = userRepository.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + phoneNumber));

        user.setPreferredLanguage(code);
        userRepository.save(user);
        return code;
    }

    public void changePassword(String phoneNumber, String currentPassword, String newPassword) {
        User user = userRepository.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + phoneNumber));

        if (!passwordEncoder.matches(currentPassword, user.getPassword())) {
            throw new BadRequestException("Current password is incorrect");
        }

        if (newPassword == null || newPassword.trim().length() < 6) {
            throw new BadRequestException("New password must be at least 6 characters long");
        }

        user.setPassword(passwordEncoder.encode(newPassword.trim()));
        userRepository.save(user);
    }

    public Map<String, Object> getCustomerStats(String phoneNumber) {
        User user = userRepository.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("Customer not found with phone: " + phoneNumber));

        List<Ride> rides = rideRepository.findByCustomerOrderByCreatedAtDesc(user);

        long totalTrips = rides.size();
        long completedTrips = rides.stream()
                .filter(r -> r.getStatus() == RideStatus.RIDE_COMPLETED)
                .count();
        long ongoingTrips = rides.stream()
                .filter(r -> r.getStatus() == RideStatus.SEARCHING_DRIVER
                        || r.getStatus() == RideStatus.DRIVER_ASSIGNED
                        || r.getStatus() == RideStatus.DRIVER_ARRIVING
                        || r.getStatus() == RideStatus.DRIVER_ARRIVED
                        || r.getStatus() == RideStatus.RIDE_STARTED)
                .count();
        long cancelledTrips = rides.stream()
                .filter(r -> r.getStatus() == RideStatus.CANCELLED)
                .count();

        Map<String, Object> stats = new HashMap<>();
        stats.put("totalTrips", totalTrips);
        stats.put("completedTrips", completedTrips);
        stats.put("ongoingTrips", ongoingTrips);
        stats.put("cancelledTrips", cancelledTrips);
        return stats;
    }
}

