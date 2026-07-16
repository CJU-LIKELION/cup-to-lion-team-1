package com.cuptolion.backend.service;

import com.cuptolion.backend.domain.Item;
import com.cuptolion.backend.domain.Rental;
import com.cuptolion.backend.domain.User;
import com.cuptolion.backend.dto.RentalDtos.RentalRequest;
import com.cuptolion.backend.dto.RentalDtos.RentalResponse;
import com.cuptolion.backend.repository.ItemRepository;
import com.cuptolion.backend.repository.RentalRepository;
import com.cuptolion.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class RentalService {

    private final RentalRepository rentalRepository;
    private final ItemRepository itemRepository;
    private final UserRepository userRepository;

    @Transactional
    public RentalResponse createRental(RentalRequest request) {
        Item item = itemRepository.findById(request.itemId())
                .orElseThrow(() -> new IllegalArgumentException("Item not found: " + request.itemId()));
        User renter = userRepository.findById(request.renterId())
                .orElseThrow(() -> new IllegalArgumentException("User not found: " + request.renterId()));

        Rental rental = Rental.builder()
                .item(item)
                .renter(renter)
                .owner(item.getUser())
                .startDate(request.startDate())
                .endDate(request.endDate())
                .build();
        rental = rentalRepository.save(rental);

        item.setStatus(Item.ItemStatus.RESERVED);

        return RentalResponse.from(rental);
    }

    @Transactional
    public RentalResponse updateStatus(Long rentalId, Rental.RentalStatus status) {
        Rental rental = rentalRepository.findById(rentalId)
                .orElseThrow(() -> new IllegalArgumentException("Rental not found: " + rentalId));
        rental.setStatus(status);

        if (status == Rental.RentalStatus.RETURNED || status == Rental.RentalStatus.CANCELLED) {
            rental.getItem().setStatus(Item.ItemStatus.AVAILABLE);
        } else if (status == Rental.RentalStatus.RENTING) {
            rental.getItem().setStatus(Item.ItemStatus.RENTED);
        }

        return RentalResponse.from(rental);
    }

    @Transactional(readOnly = true)
    public List<RentalResponse> getByRenter(Long renterId) {
        return rentalRepository.findByRenterId(renterId).stream().map(RentalResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public List<RentalResponse> getByOwner(Long ownerId) {
        return rentalRepository.findByOwnerId(ownerId).stream().map(RentalResponse::from).toList();
    }
}
