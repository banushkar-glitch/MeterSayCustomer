package com.metersay.metersay_backend.websocket;

import com.metersay.metersay_backend.security.JwtUtils;
import com.metersay.metersay_backend.service.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.ServerHttpRequest;
import org.springframework.http.server.ServerHttpResponse;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.WebSocketHandler;
import org.springframework.web.socket.server.HandshakeInterceptor;
import org.springframework.web.util.UriComponentsBuilder;

import java.util.List;
import java.util.Map;

@Component
@RequiredArgsConstructor
public class RideChatHandshakeInterceptor implements HandshakeInterceptor {

    public static final String ATTR_RIDE_ID = "rideId";
    public static final String ATTR_USER_ID = "userId";
    public static final String ATTR_PHONE_NUMBER = "phoneNumber";
    public static final String ATTR_ROLE = "role";

    private final JwtUtils jwtUtils;
    private final ChatService chatService;

    @Override
    public boolean beforeHandshake(
            ServerHttpRequest request,
            ServerHttpResponse response,
            WebSocketHandler wsHandler,
            Map<String, Object> attributes) {

        Map<String, String> queryParams = UriComponentsBuilder
                .fromUri(request.getURI())
                .build()
                .getQueryParams()
                .toSingleValueMap();

        String token = resolveToken(request, queryParams);
        if (token == null || !jwtUtils.validateToken(token)) {
            response.setStatusCode(HttpStatus.UNAUTHORIZED);
            return false;
        }

        String rawRideId = queryParams.get("rideId");
        Long rideId;
        try {
            rideId = rawRideId != null ? Long.parseLong(rawRideId.trim()) : null;
        } catch (NumberFormatException e) {
            rideId = null;
        }
        if (rideId == null || rideId <= 0) {
            response.setStatusCode(HttpStatus.BAD_REQUEST);
            return false;
        }

        String phoneNumber = jwtUtils.getPhoneNumberFromToken(token);
        try {
            ChatService.ParticipantContext ctx = chatService.verifyParticipant(rideId, phoneNumber);
            attributes.put(ATTR_RIDE_ID, rideId);
            attributes.put(ATTR_USER_ID, ctx.user().getId());
            attributes.put(ATTR_PHONE_NUMBER, phoneNumber);
            attributes.put(ATTR_ROLE, ctx.role().name());
            return true;
        } catch (AccessDeniedException ex) {
            response.setStatusCode(HttpStatus.FORBIDDEN);
            return false;
        } catch (Exception ex) {
            response.setStatusCode(HttpStatus.BAD_REQUEST);
            return false;
        }
    }

    @Override
    public void afterHandshake(
            ServerHttpRequest request,
            ServerHttpResponse response,
            WebSocketHandler wsHandler,
            Exception exception) {
    }

    private String resolveToken(ServerHttpRequest request, Map<String, String> queryParams) {
        List<String> authHeaders = request.getHeaders().get("Authorization");
        if (authHeaders != null) {
            for (String header : authHeaders) {
                if (header != null && header.startsWith("Bearer ")) {
                    return header.substring(7).trim();
                }
            }
        }
        String queryToken = queryParams.get("token");
        return (queryToken != null && !queryToken.trim().isEmpty()) ? queryToken.trim() : null;
    }
}
