package com.cuptolion.backend.dto;

import java.util.List;

public record ItemCreateRequest(
        Long userId,
        String category,
        String title,
        String description,
        Long deposit,
        Long pricePerDay,
        List<String> imageUrls
) {}
