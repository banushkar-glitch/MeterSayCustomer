package com.metersay.metersay_backend.service;

import com.metersay.metersay_backend.dto.ChatMessageResponse;
import com.metersay.metersay_backend.exception.BadRequestException;
import com.metersay.metersay_backend.exception.ResourceNotFoundException;
import com.metersay.metersay_backend.model.*;
import com.metersay.metersay_backend.repository.ChatMessageRepository;
import com.metersay.metersay_backend.repository.RideRepository;
import com.metersay.metersay_backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ChatService {

    private static final int MAX_MESSAGE_LENGTH = 1000;
    private static final Set<RideStatus> CHAT_ACTIVE_STATUSES = EnumSet.of(
            RideStatus.DRIVER_ASSIGNED,
            RideStatus.DRIVER_ARRIVING,
            RideStatus.DRIVER_ARRIVED,
            RideStatus.RIDE_STARTED
    );

    private final ChatMessageRepository chatMessageRepository;
    private final RideRepository rideRepository;
    private final UserRepository userRepository;

    @Transactional(readOnly = true)
    public ParticipantContext verifyParticipant(Long rideId, String phoneNumber) {
        if (rideId == null || rideId <= 0) {
            throw new BadRequestException("Valid rideId is required");
        }
        User user = userRepository.findByPhoneNumber(phoneNumber)
                .orElseThrow(() -> new UsernameNotFoundException("User not found with phone: " + phoneNumber));

        Ride ride = rideRepository.findById(rideId)
                .orElseThrow(() -> new ResourceNotFoundException("Ride not found with id: " + rideId));

        if (ride.getDriver() == null) {
            throw new BadRequestException("Chat is unavailable until a driver is assigned to this ride");
        }

        boolean isCustomer = ride.getCustomer() != null && ride.getCustomer().getId().equals(user.getId());
        boolean isDriver = ride.getDriver().getId().equals(user.getId());
        if (!isCustomer && !isDriver) {
            throw new AccessDeniedException("You are not authorized to access this ride conversation");
        }

        Role participantRole = isCustomer ? Role.CUSTOMER : Role.DRIVER;
        return new ParticipantContext(ride, user, participantRole);
    }

    @Transactional(readOnly = true)
    public List<ChatMessageResponse> getMessages(Long rideId, String phoneNumber) {
        verifyParticipant(rideId, phoneNumber);
        return chatMessageRepository.findByRideIdOrderByCreatedAtAscIdAsc(rideId).stream()
                .map(this::toResponse)
                .collect(Collectors.toList());
    }

    @Transactional
    public ChatMessageResponse sendMessage(
            Long rideId,
            String phoneNumber,
            String rawContent,
            boolean recipientOnline) {
        ParticipantContext ctx = verifyParticipant(rideId, phoneNumber);

        if (!CHAT_ACTIVE_STATUSES.contains(ctx.ride().getStatus())) {
            throw new BadRequestException(
                    "Chat messaging is closed for ride status: " + ctx.ride().getStatus()
            );
        }

        String trimmed = rawContent != null ? rawContent.trim() : "";
        if (trimmed.isEmpty()) {
            throw new BadRequestException("Message content cannot be empty");
        }
        if (trimmed.length() > MAX_MESSAGE_LENGTH) {
            throw new BadRequestException("Message cannot exceed " + MAX_MESSAGE_LENGTH + " characters");
        }

        LocalDateTime now = LocalDateTime.now();
        ChatMessage message = ChatMessage.builder()
                .ride(ctx.ride())
                .sender(ctx.user())
                .senderRole(ctx.role())
                .content(trimmed)
                .status(recipientOnline ? MessageDeliveryStatus.DELIVERED : MessageDeliveryStatus.SENT)
                .createdAt(now)
                .deliveredAt(recipientOnline ? now : null)
                .build();

        ChatMessage saved = chatMessageRepository.save(message);
        return toResponse(saved);
    }

    @Transactional
    public List<Long> markIncomingAsDelivered(Long rideId, String phoneNumber) {
        ParticipantContext ctx = verifyParticipant(rideId, phoneNumber);
        List<ChatMessage> pending = chatMessageRepository.findByRideIdAndSenderIdNotAndStatus(
                rideId,
                ctx.user().getId(),
                MessageDeliveryStatus.SENT
        );
        if (pending.isEmpty()) {
            return List.of();
        }
        LocalDateTime now = LocalDateTime.now();
        List<Long> updatedIds = new ArrayList<>(pending.size());
        for (ChatMessage msg : pending) {
            msg.setStatus(MessageDeliveryStatus.DELIVERED);
            if (msg.getDeliveredAt() == null) {
                msg.setDeliveredAt(now);
            }
            updatedIds.add(msg.getId());
        }
        chatMessageRepository.saveAll(pending);
        return updatedIds;
    }

    @Transactional
    public List<Long> markIncomingAsRead(Long rideId, String phoneNumber) {
        ParticipantContext ctx = verifyParticipant(rideId, phoneNumber);
        List<ChatMessage> unread = chatMessageRepository.findByRideIdAndSenderIdNotAndStatusNot(
                rideId,
                ctx.user().getId(),
                MessageDeliveryStatus.READ
        );
        if (unread.isEmpty()) {
            return List.of();
        }
        LocalDateTime now = LocalDateTime.now();
        List<Long> updatedIds = new ArrayList<>(unread.size());
        for (ChatMessage msg : unread) {
            if (msg.getDeliveredAt() == null) {
                msg.setDeliveredAt(now);
            }
            msg.setReadAt(now);
            msg.setStatus(MessageDeliveryStatus.READ);
            updatedIds.add(msg.getId());
        }
        chatMessageRepository.saveAll(unread);
        return updatedIds;
    }

    public ChatMessageResponse toResponse(ChatMessage msg) {
        return ChatMessageResponse.builder()
                .id(msg.getId())
                .rideId(msg.getRide().getId())
                .senderId(msg.getSender().getId())
                .senderName(msg.getSender().getName())
                .senderRole(msg.getSenderRole())
                .content(msg.getContent())
                .status(msg.getStatus())
                .createdAt(msg.getCreatedAt())
                .deliveredAt(msg.getDeliveredAt())
                .readAt(msg.getReadAt())
                .build();
    }

    public record ParticipantContext(Ride ride, User user, Role role) {}
}
