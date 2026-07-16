package com.cuptolion.backend.controller;

import com.cuptolion.backend.dto.ItemCreateRequest;
import com.cuptolion.backend.dto.ItemResponse;
import com.cuptolion.backend.service.ItemService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/items")
@RequiredArgsConstructor
public class ItemController {

    private final ItemService itemService;

    @GetMapping
    public List<ItemResponse> list() {
        return itemService.getAllItems();
    }

    @GetMapping("/{id}")
    public ItemResponse detail(@PathVariable Long id) {
        return itemService.getItem(id);
    }

    @PostMapping
    public ItemResponse create(@RequestBody ItemCreateRequest request) {
        return itemService.createItem(request);
    }
}
