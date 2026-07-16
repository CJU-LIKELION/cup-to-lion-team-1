package com.cuptolion.backend.controller;

import com.cuptolion.backend.dto.RentalDtos.RentalRequest;
import com.cuptolion.backend.dto.RentalDtos.RentalResponse;
import com.cuptolion.backend.dto.RentalDtos.StatusUpdateRequest;
import com.cuptolion.backend.service.RentalService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/rentals")
@RequiredArgsConstructor
public class RentalController {

    private final RentalService rentalService;

    @PostMapping
    public RentalResponse create(@RequestBody RentalRequest request) {
        return rentalService.createRental(request);
    }

    @PatchMapping("/{id}/status")
    public RentalResponse updateStatus(@PathVariable Long id, @RequestBody StatusUpdateRequest request) {
        return rentalService.updateStatus(id, request.status());
    }

    @GetMapping("/renter/{userId}")
    public List<RentalResponse> byRenter(@PathVariable Long userId) {
        return rentalService.getByRenter(userId);
    }

    @GetMapping("/owner/{userId}")
    public List<RentalResponse> byOwner(@PathVariable Long userId) {
        return rentalService.getByOwner(userId);
    }
}
