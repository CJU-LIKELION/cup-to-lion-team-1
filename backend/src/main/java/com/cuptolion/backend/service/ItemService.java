package com.cuptolion.backend.service;

import com.cuptolion.backend.domain.Category;
import com.cuptolion.backend.domain.Item;
import com.cuptolion.backend.domain.ItemImage;
import com.cuptolion.backend.domain.User;
import com.cuptolion.backend.dto.ItemCreateRequest;
import com.cuptolion.backend.dto.ItemResponse;
import com.cuptolion.backend.repository.CategoryRepository;
import com.cuptolion.backend.repository.ItemImageRepository;
import com.cuptolion.backend.repository.ItemRepository;
import com.cuptolion.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ItemService {

    private final ItemRepository itemRepository;
    private final ItemImageRepository itemImageRepository;
    private final UserRepository userRepository;
    private final CategoryRepository categoryRepository;

    @Transactional(readOnly = true)
    public List<ItemResponse> getAllItems() {
        return itemRepository.findAll().stream()
                .map(item -> ItemResponse.from(item, imageUrlsOf(item)))
                .toList();
    }

    @Transactional(readOnly = true)
    public ItemResponse getItem(Long id) {
        Item item = itemRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Item not found: " + id));
        return ItemResponse.from(item, imageUrlsOf(item));
    }

    private List<String> imageUrlsOf(Item item) {
        return itemImageRepository.findByItemId(item.getId()).stream()
                .map(ItemImage::getImageUrl)
                .toList();
    }

    @Transactional
    public ItemResponse createItem(ItemCreateRequest request) {
        User user = userRepository.findById(request.userId())
                .orElseThrow(() -> new IllegalArgumentException("User not found: " + request.userId()));

        Category category = categoryRepository.findByName(request.category())
                .orElseGet(() -> categoryRepository.save(Category.builder()
                        .name(request.category())
                        .carbonCoef(new BigDecimal("1.0"))
                        .build()));

        Item item = Item.builder()
                .user(user)
                .category(category)
                .title(request.title())
                .description(request.description())
                .deposit(request.deposit() == null ? 0L : request.deposit())
                .rentalFee(request.pricePerDay() == null ? 0L : request.pricePerDay())
                .latitude(BigDecimal.ZERO)
                .longitude(BigDecimal.ZERO)
                .build();
        item = itemRepository.save(item);

        if (request.imageUrls() != null) {
            for (String url : request.imageUrls()) {
                itemImageRepository.save(ItemImage.builder().item(item).imageUrl(url).build());
            }
        }

        return ItemResponse.from(item, imageUrlsOf(item));
    }
}
