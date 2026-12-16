package com.metersay.metersay_backend.repository;

import com.metersay.metersay_backend.model.LocationSearchHistory;
import com.metersay.metersay_backend.model.LocationType;
import com.metersay.metersay_backend.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LocationSearchHistoryRepository extends JpaRepository<LocationSearchHistory, Long> {

    List<LocationSearchHistory> findByCustomerAndLocationTypeOrderByLastSearchedAtDesc(
            User customer,
            LocationType locationType
    );

    List<LocationSearchHistory> findTop30ByCustomerAndLocationTypeOrderByLastSearchedAtDesc(
            User customer,
            LocationType locationType
    );
}
