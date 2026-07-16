package com.cuptolion.backend.dto;

import com.cuptolion.backend.domain.Rental;

import java.time.LocalDate;
import java.time.LocalDateTime;

public class RentalDtos {

    public record RentalRequest(
            Long itemId,
            Long renterId,
            LocalDate startDate,
            LocalDate endDate
    ) {}

    public record StatusUpdateRequest(
            Rental.RentalStatus status
    ) {}

    public record RentalResponse(
            Long id,
            Long itemId,
            String itemTitle,
            Long renterId,
            String renterName,
            Long ownerId,
            String ownerName,
            String status,
            LocalDate startDate,
            LocalDate endDate,
            LocalDateTime createdAt
    ) {
        public static RentalResponse from(Rental rental) {
            return new RentalResponse(
                    rental.getId(),
                    rental.getItem().getId(),
                    rental.getItem().getTitle(),
                    rental.getRenter().getId(),
                    rental.getRenter().getNickname(),
                    rental.getOwner().getId(),
                    rental.getOwner().getNickname(),
                    rental.getStatus().name(),
                    rental.getStartDate(),
                    rental.getEndDate(),
                    rental.getCreatedAt()
            );
        }
    }
}
