package com.watchlistplus.service;

import com.watchlistplus.dto.DashboardSummaryResponse;
import com.watchlistplus.entity.ItemStatus;
import com.watchlistplus.entity.ItemType;
import com.watchlistplus.entity.User;
import com.watchlistplus.entity.WatchItem;
import com.watchlistplus.repository.WatchItemRepository;
import java.time.YearMonth;
import java.time.ZoneId;
import java.util.Arrays;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class DashboardService {
    private final WatchItemRepository watchItemRepository;

    public DashboardService(WatchItemRepository watchItemRepository) {
        this.watchItemRepository = watchItemRepository;
    }

    @Transactional(readOnly = true)
    public DashboardSummaryResponse summary(User user) {
        Map<String, Long> byType = Arrays.stream(ItemType.values())
                .collect(Collectors.toMap(Enum::name, type -> watchItemRepository.countByUserAndType(user, type)));
        Map<String, Long> byStatus = Arrays.stream(ItemStatus.values())
                .collect(Collectors.toMap(Enum::name, status -> watchItemRepository.countByUserAndStatus(user, status)));
        long favorites = watchItemRepository.countByUserAndFavoriteTrue(user);
        long total = watchItemRepository.countByUser(user);
        Double averageRating = watchItemRepository.averageRating(user);
        YearMonth currentMonth = YearMonth.now(ZoneId.systemDefault());
        long completedThisMonth = watchItemRepository.findAll((root, query, cb) -> cb.and(
                cb.equal(root.get("user"), user),
                cb.equal(root.get("status"), ItemStatus.COMPLETED)
        )).stream()
                .map(WatchItem::getFinishDate)
                .filter(date -> date != null && YearMonth.from(date).equals(currentMonth))
                .count();

        return new DashboardSummaryResponse(
                total,
                watchItemRepository.countByUserAndStatus(user, ItemStatus.PLANNED),
                watchItemRepository.countByUserAndStatus(user, ItemStatus.IN_PROGRESS),
                watchItemRepository.countByUserAndStatus(user, ItemStatus.COMPLETED),
                favorites,
                averageRating == null ? 0.0 : averageRating,
                completedThisMonth,
                byType,
                byStatus,
                Map.of("favorites", favorites, "notFavorites", Math.max(0, total - favorites)),
                watchItemRepository.findTop5ByUserAndRatingIsNotNullOrderByRatingDescUpdatedAtDesc(user).stream()
                        .map(WatchItemMapper::toResponse)
                        .toList()
        );
    }
}
