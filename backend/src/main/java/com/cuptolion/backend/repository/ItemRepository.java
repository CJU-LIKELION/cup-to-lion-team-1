package com.cuptolion.backend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import com.cuptolion.backend.domain.Item;
import java.util.List;

@Repository
public interface ItemRepository extends JpaRepository<Item, Long> {

    List<Item> findByStatus(Item.ItemStatus status);

    List<Item> findByUserId(Long userId);
}