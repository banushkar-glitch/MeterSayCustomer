package com.metersay.metersay_backend.dto;

import com.metersay.metersay_backend.model.MessageDeliveryStatus;
import com.metersay.metersay_backend.model.Role;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ChatMessageResponse {

    private Long id;
    private Long rideId;
    private Long senderId;
    private String senderName;
    private Role senderRole;
    private String content;
    private MessageDeliveryStatus status;
    private LocalDateTime createdAt;
    private LocalDateTime deliveredAt;
    private LocalDateTime readAt;
}
