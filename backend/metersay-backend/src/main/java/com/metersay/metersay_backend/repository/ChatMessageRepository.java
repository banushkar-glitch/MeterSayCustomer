package com.metersay.metersay_backend.repository;

import com.metersay.metersay_backend.model.ChatMessage;
import com.metersay.metersay_backend.model.MessageDeliveryStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ChatMessageRepository extends JpaRepository<ChatMessage, Long> {

    List<ChatMessage> findByRideIdOrderByCreatedAtAscIdAsc(Long rideId);

    List<ChatMessage> findByRideIdAndSenderIdNotAndStatus(
            Long rideId,
            Long senderId,
            MessageDeliveryStatus status
    );

    List<ChatMessage> findByRideIdAndSenderIdNotAndStatusNot(
            Long rideId,
            Long senderId,
            MessageDeliveryStatus status
    );
}
