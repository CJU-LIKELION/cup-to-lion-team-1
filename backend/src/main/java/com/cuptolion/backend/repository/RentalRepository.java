package com.cuptolion.backend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import com.cuptolion.backend.domain.Rental;
import java.util.List;

@Repository
public interface RentalRepository extends JpaRepository<Rental, Long> {

    List<Rental> findByRenterId(Long renterId);

    List<Rental> findByOwnerId(Long ownerId);

    List<Rental> findByItemId(Long itemId);
}