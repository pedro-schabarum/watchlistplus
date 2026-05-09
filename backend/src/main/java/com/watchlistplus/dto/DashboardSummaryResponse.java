package com.watchlistplus.dto;

import java.util.List;
import java.util.Map;

public record DashboardSummaryResponse(
        long total,
        long pending,
        long inProgress,
        long completed,
        long favorites,
        double averageRating,
        long completedThisMonth,
        Map<String, Long> byType,
        Map<String, Long> byStatus,
        Map<String, Long> favoriteDistribution,
        List<WatchItemResponse> topRated
) {}
