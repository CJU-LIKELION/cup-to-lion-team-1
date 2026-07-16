package com.cuptolion.backend.dto;

import com.cuptolion.backend.domain.Item;

import java.math.BigDecimal;
import java.util.List;

public record ItemResponse(
        Long id,
        String title,
        String description,
        String category,
        Long pricePerDay,
        Long deposit,
        List<String> imageUrls,
        Long ownerId,
        String ownerName,
        BigDecimal ownerMannerTemp,
        String status
) {
    public static ItemResponse from(Item item, List<String> imageUrls) {
        return new ItemResponse(
                item.getId(),
                item.getTitle(),
                item.getDescription(),
                item.getCategory().getName(),
                item.getRentalFee(),
                item.getDeposit(),
                imageUrls,
                item.getUser().getId(),
                item.getUser().getNickname(),
                item.getUser().getMannerTemperature(),
                item.getStatus().name()
        );
    }
}
