package com.cuptolion.backend.service;

import com.cuptolion.backend.domain.User;
import com.cuptolion.backend.dto.AuthDtos.LoginRequest;
import com.cuptolion.backend.dto.AuthDtos.RegisterRequest;
import com.cuptolion.backend.dto.AuthDtos.UserResponse;
import com.cuptolion.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;

    @Transactional
    public UserResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.email())) {
            throw new IllegalArgumentException("Email already registered: " + request.email());
        }
        User user = User.builder()
                .email(request.email())
                .password(request.password())
                .nickname(request.nickname())
                .phoneNumber(request.phoneNumber())
                .build();
        return UserResponse.from(userRepository.save(user));
    }

    @Transactional(readOnly = true)
    public UserResponse login(LoginRequest request) {
        User user = userRepository.findByEmail(request.email())
                .orElseThrow(() -> new IllegalArgumentException("Invalid email or password"));
        if (!user.getPassword().equals(request.password())) {
            throw new IllegalArgumentException("Invalid email or password");
        }
        return UserResponse.from(user);
    }
}
