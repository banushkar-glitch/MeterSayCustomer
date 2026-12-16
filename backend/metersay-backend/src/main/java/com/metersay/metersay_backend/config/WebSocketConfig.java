package com.metersay.metersay_backend.config;

import com.metersay.metersay_backend.websocket.RideChatHandshakeInterceptor;
import com.metersay.metersay_backend.websocket.RideChatWebSocketHandler;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.EnableWebSocket;
import org.springframework.web.socket.config.annotation.WebSocketConfigurer;
import org.springframework.web.socket.config.annotation.WebSocketHandlerRegistry;

@Configuration
@EnableWebSocket
@RequiredArgsConstructor
public class WebSocketConfig implements WebSocketConfigurer {

    private final RideChatWebSocketHandler rideChatWebSocketHandler;
    private final RideChatHandshakeInterceptor rideChatHandshakeInterceptor;

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(rideChatWebSocketHandler, "/ws/chat")
                .addInterceptors(rideChatHandshakeInterceptor)
                .setAllowedOriginPatterns("*");
    }
}
