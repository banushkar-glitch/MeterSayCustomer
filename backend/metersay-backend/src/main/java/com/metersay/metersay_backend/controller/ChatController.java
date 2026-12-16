package com.metersay.metersay_backend.controller;

import com.metersay.metersay_backend.dto.ChatMessageResponse;
import com.metersay.metersay_backend.dto.SendChatMessageRequest;
import com.metersay.metersay_backend.service.ChatService;
import com.metersay.metersay_backend.websocket.RideChatWebSocketHandler;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/rides/{rideId}/chat")
@RequiredArgsConstructor
public class ChatController {

    private final ChatService chatService;
    private final RideChatWebSocketHandler webSocketHandler;

    @GetMapping("/messages")
    public ResponseEntity<List<ChatMessageResponse>> getMessages(
            @PathVariable Long rideId,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        List<Long> readIds = chatService.markIncomingAsRead(rideId, phoneNumber);
        if (!readIds.isEmpty()) {
            webSocketHandler.broadcastStatusUpdate(rideId, "READ", readIds);
        }
        return ResponseEntity.ok(chatService.getMessages(rideId, phoneNumber));
    }

    @PostMapping("/messages")
    public ResponseEntity<ChatMessageResponse> sendMessage(
            @PathVariable Long rideId,
            @Valid @RequestBody SendChatMessageRequest request,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        ChatService.ParticipantContext ctx = chatService.verifyParticipant(rideId, phoneNumber);
        boolean recipientOnline = webSocketHandler.isOtherParticipantOnline(rideId, ctx.user().getId());
        ChatMessageResponse saved = chatService.sendMessage(
                rideId,
                phoneNumber,
                request.getContent(),
                recipientOnline
        );
        webSocketHandler.broadcastMessage(rideId, saved);
        return new ResponseEntity<>(saved, HttpStatus.CREATED);
    }

    @PostMapping("/read")
    public ResponseEntity<Map<String, Object>> markAsRead(
            @PathVariable Long rideId,
            Authentication authentication) {
        String phoneNumber = authentication.getName();
        List<Long> readIds = chatService.markIncomingAsRead(rideId, phoneNumber);
        if (!readIds.isEmpty()) {
            webSocketHandler.broadcastStatusUpdate(rideId, "READ", readIds);
        }
        return ResponseEntity.ok(Map.of(
                "rideId", rideId,
                "updatedCount", readIds.size(),
                "messageIds", readIds
        ));
    }
}
