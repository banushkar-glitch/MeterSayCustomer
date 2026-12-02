package com.metersay.metersay_backend.service;

import com.metersay.metersay_backend.dto.UserProfileResponse;
import com.metersay.metersay_backend.exception.BadRequestException;
import com.metersay.metersay_backend.model.Ride;
import com.metersay.metersay_backend.model.RideStatus;
import com.metersay.metersay_backend.model.User;
import com.metersay.metersay_backend.repository.RideRepository;
import com.metersay.metersay_backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;
    private final RideRepository rideRepository;
    private final PasswordEncoder passwordEncoder;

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

        return UserProfileResponse.builder()
                .id(user.getId())
                .name(user.getName())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole().name())
                .preferredLanguage(normalizeLanguageCode(user.getPreferredLanguage()))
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

