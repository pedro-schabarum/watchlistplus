package com.watchlistplus.repository;

import com.watchlistplus.entity.ItemStatus;
import com.watchlistplus.entity.ItemType;
import com.watchlistplus.entity.User;
import com.watchlistplus.entity.WatchItem;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface WatchItemRepository extends JpaRepository<WatchItem, Long>, JpaSpecificationExecutor<WatchItem> {
    @EntityGraph(attributePaths = "tags")
    Optional<WatchItem> findByIdAndUser(Long id, User user);

    @EntityGraph(attributePaths = "tags")
    List<WatchItem> findByUser(User user, org.springframework.data.domain.Sort sort);

    boolean existsByUserAndSourceAndExternalIdAndMediaType(User user, String source, String externalId, String mediaType);

    long countByUser(User user);
    long countByUserAndStatus(User user, ItemStatus status);
    long countByUserAndFavoriteTrue(User user);
    long countByUserAndType(User user, ItemType type);

    @Query("select avg(w.rating) from WatchItem w where w.user = :user and w.rating is not null")
    Double averageRating(@Param("user") User user);

    @EntityGraph(attributePaths = "tags")
    List<WatchItem> findTop5ByUserAndRatingIsNotNullOrderByRatingDescUpdatedAtDesc(User user);
}
