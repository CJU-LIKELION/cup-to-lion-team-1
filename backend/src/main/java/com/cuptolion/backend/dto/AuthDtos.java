package com.cuptolion.backend.dto;

import com.cuptolion.backend.domain.User;

import java.math.BigDecimal;

public class AuthDtos {

    public record RegisterRequest(
            String email,
            String password,
            String nickname,
            String phoneNumber
    ) {}

    public record LoginRequest(
            String email,
            String password
    ) {}

    public record UserResponse(
            Long id,
            String email,
            String nickname,
            BigDecimal mannerTemperature,
            Long esgPoints
    ) {
        public static UserResponse from(User user) {
            return new UserResponse(
                    user.getId(),
                    user.getEmail(),
                    user.getNickname(),
                    user.getMannerTemperature(),
                    user.getEsgPoints()
            );
        }
    }
}
