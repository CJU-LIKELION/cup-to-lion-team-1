package com.cuptolion.backend.config;

import com.cuptolion.backend.domain.Category;
import com.cuptolion.backend.domain.Item;
import com.cuptolion.backend.domain.User;
import com.cuptolion.backend.repository.CategoryRepository;
import com.cuptolion.backend.repository.ItemRepository;
import com.cuptolion.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;

@Component
@RequiredArgsConstructor
public class DataSeeder implements CommandLineRunner {

    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;
    private final ItemRepository itemRepository;

    @Override
    @Transactional
    public void run(String... args) {
        if (userRepository.count() > 0) {
            return;
        }

        User owner1 = userRepository.save(User.builder()
                .email("tool_king@example.com")
                .password("password")
                .nickname("동네 공구왕")
                .phoneNumber("010-1111-1111")
                .mannerTemperature(new BigDecimal("43.5"))
                .build());

        User owner2 = userRepository.save(User.builder()
                .email("green_camper@example.com")
                .password("password")
                .nickname("초록캠퍼")
                .phoneNumber("010-2222-2222")
                .mannerTemperature(new BigDecimal("39.8"))
                .build());

        userRepository.save(User.builder()
                .email("demo@example.com")
                .password("password")
                .nickname("데모유저")
                .phoneNumber("010-0000-0000")
                .mannerTemperature(new BigDecimal("41.2"))
                .build());

        Category tools = categoryRepository.save(Category.builder().name("공구").carbonCoef(new BigDecimal("1.5")).build());
        Category camping = categoryRepository.save(Category.builder().name("캠핑").carbonCoef(new BigDecimal("2.0")).build());
        categoryRepository.save(Category.builder().name("생활가전").carbonCoef(new BigDecimal("1.2")).build());
        categoryRepository.save(Category.builder().name("육아").carbonCoef(new BigDecimal("1.0")).build());

        itemRepository.save(Item.builder()
                .user(owner1)
                .category(tools)
                .title("보쉬 가정용 전동 드릴 세트")
                .description("가정에서 간단한 선반 설치나 가구 조립용으로 쓰기 딱 좋은 보쉬 전동드릴입니다.")
                .deposit(10000L)
                .rentalFee(2000L)
                .latitude(new BigDecimal("37.500"))
                .longitude(new BigDecimal("127.036"))
                .build());

        itemRepository.save(Item.builder()
                .user(owner2)
                .category(camping)
                .title("감성 캠핑 텐트 (3-4인용 원터치)")
                .description("한강이나 근교 캠핑장에서 유용하게 쓰실 수 있는 원터치 텐트입니다.")
                .deposit(30000L)
                .rentalFee(8000L)
                .latitude(new BigDecimal("37.492"))
                .longitude(new BigDecimal("127.053"))
                .build());
    }
}
