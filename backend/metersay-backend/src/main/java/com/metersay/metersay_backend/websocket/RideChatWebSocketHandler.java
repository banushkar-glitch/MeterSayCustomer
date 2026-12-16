package com.metersay.metersay_backend.websocket;

import com.metersay.metersay_backend.dto.ChatMessageResponse;
import com.metersay.metersay_backend.service.ChatService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.TextWebSocketHandler;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

@Component
@RequiredArgsConstructor
@Slf4j
public class RideChatWebSocketHandler extends TextWebSocketHandler {

    private final ChatService chatService;
    private final ObjectMapper objectMapper;

    private final ConcurrentHashMap<Long, Set<WebSocketSession>> rideSessions = new ConcurrentHashMap<>();

    @Override
    public void afterConnectionEstablished(WebSocketSession session) {
        Long rideId = (Long) session.getAttributes().get(RideChatHandshakeInterceptor.ATTR_RIDE_ID);
        String phone = (String) session.getAttributes().get(RideChatHandshakeInterceptor.ATTR_PHONE_NUMBER);
        if (rideId == null || phone == null) {
            closeQuietly(session);
            return;
        }

        rideSessions.computeIfAbsent(rideId, k -> ConcurrentHashMap.newKeySet()).add(session);

        try {
            List<Long> deliveredIds = chatService.markIncomingAsDelivered(rideId, phone);
            if (!deliveredIds.isEmpty()) {
                broadcastStatusUpdate(rideId, "DELIVERED", deliveredIds);
            }
        } catch (Exception e) {
            log.warn("Failed marking delivered on WebSocket connect for ride {}: {}", rideId, e.getMessage());
        }
    }

    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) {
        Long rideId = (Long) session.getAttributes().get(RideChatHandshakeInterceptor.ATTR_RIDE_ID);
        Long userId = (Long) session.getAttributes().get(RideChatHandshakeInterceptor.ATTR_USER_ID);
        String phone = (String) session.getAttributes().get(RideChatHandshakeInterceptor.ATTR_PHONE_NUMBER);
        if (rideId == null || userId == null || phone == null) {
            closeQuietly(session);
            return;
        }

        try {
            Map<String, Object> payload = objectMapper.readValue(
                    message.getPayload(),
                    new TypeReference<Map<String, Object>>() {}
            );
            String action = String.valueOf(payload.getOrDefault("action", "")).trim().toUpperCase();

            switch (action) {
                case "SEND" -> {
                    String content = payload.get("content") != null
                            ? payload.get("content").toString()
                            : "";
                    boolean recipientOnline = isOtherParticipantOnline(rideId, userId);
                    ChatMessageResponse saved = chatService.sendMessage(
                            rideId,
                            phone,
                            content,
                            recipientOnline
                    );
                    broadcastMessage(rideId, saved);
                }
                case "READ" -> {
                    List<Long> readIds = chatService.markIncomingAsRead(rideId, phone);
                    if (!readIds.isEmpty()) {
                        broadcastStatusUpdate(rideId, "READ", readIds);
                    }
                }
                case "DELIVERED" -> {
                    List<Long> deliveredIds = chatService.markIncomingAsDelivered(rideId, phone);
                    if (!deliveredIds.isEmpty()) {
                        broadcastStatusUpdate(rideId, "DELIVERED", deliveredIds);
                    }
                }
                case "PING" -> sendToSession(session, Map.of("event", "PONG"));
                default -> sendToSession(session, Map.of(
                        "event", "ERROR",
                        "message", "Unsupported chat action"
                ));
            }
        } catch (Exception e) {
            sendToSession(session, Map.of(
                    "event", "ERROR",
                    "message", e.getMessage() != null ? e.getMessage() : "Unable to process chat message"
            ));
        }
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) {
        Long rideId = (Long) session.getAttributes().get(RideChatHandshakeInterceptor.ATTR_RIDE_ID);
        if (rideId != null) {
            Set<WebSocketSession> sessions = rideSessions.get(rideId);
            if (sessions != null) {
                sessions.remove(session);
                if (sessions.isEmpty()) {
                    rideSessions.remove(rideId);
                }
            }
        }
    }

    public boolean isOtherParticipantOnline(Long rideId, Long senderUserId) {
        Set<WebSocketSession> sessions = rideSessions.get(rideId);
        if (sessions == null || sessions.isEmpty()) {
            return false;
        }
        for (WebSocketSession s : sessions) {
            if (!s.isOpen()) continue;
            Object attrUserId = s.getAttributes().get(RideChatHandshakeInterceptor.ATTR_USER_ID);
            if (attrUserId instanceof Long sessionUserId && !sessionUserId.equals(senderUserId)) {
                return true;
            }
        }
        return false;
    }

    public void broadcastMessage(Long rideId, ChatMessageResponse msg) {
        broadcast(rideId, Map.of(
                "event", "MESSAGE",
                "rideId", rideId,
                "message", msg
        ));
    }

    public void broadcastStatusUpdate(Long rideId, String status, List<Long> messageIds) {
        if (messageIds == null || messageIds.isEmpty()) {
            return;
        }
        broadcast(rideId, Map.of(
                "event", "STATUS_UPDATE",
                "rideId", rideId,
                "status", status,
                "messageIds", messageIds
        ));
    }

    private void broadcast(Long rideId, Map<String, Object> body) {
        Set<WebSocketSession> sessions = rideSessions.get(rideId);
        if (sessions == null || sessions.isEmpty()) {
            return;
        }
        String json;
        try {
            json = objectMapper.writeValueAsString(body);
        } catch (Exception e) {
            log.error("Failed serializing chat broadcast for ride {}: {}", rideId, e.getMessage());
            return;
        }
        TextMessage frame = new TextMessage(json);
        for (WebSocketSession s : sessions) {
            if (!s.isOpen()) {
                sessions.remove(s);
                continue;
            }
            try {
                synchronized (s) {
                    s.sendMessage(frame);
                }
            } catch (IOException e) {
                sessions.remove(s);
            }
        }
    }

    private void sendToSession(WebSocketSession session, Map<String, Object> body) {
        if (!session.isOpen()) return;
        try {
            String json = objectMapper.writeValueAsString(body);
            synchronized (session) {
                session.sendMessage(new TextMessage(json));
            }
        } catch (Exception ignored) {
        }
    }

    private void closeQuietly(WebSocketSession session) {
        try {
            session.close(CloseStatus.POLICY_VIOLATION);
        } catch (IOException ignored) {
        }
    }
}
