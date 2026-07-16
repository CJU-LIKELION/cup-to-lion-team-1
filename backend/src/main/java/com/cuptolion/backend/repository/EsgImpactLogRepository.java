package com.cuptolion.backend.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import com.cuptolion.backend.domain.EsgImpactLog;
import java.util.List;

@Repository
public interface EsgImpactLogRepository extends JpaRepository<EsgImpactLog, Long> {
    List<EsgImpactLog> findByUserId(Long userId);
}