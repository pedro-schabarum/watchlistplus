package com.watchlistplus.dto;

import com.watchlistplus.entity.ItemStatus;
import com.watchlistplus.entity.ItemType;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

public record WatchItemResponse(
        Long id,
        String title,
        ItemType type,
        ItemStatus status,
        BigDecimal rating,
        boolean favorite,
        LocalDate startDate,
        LocalDate finishDate,
        Integer currentSeason,
        Integer currentEpisode,
        Integer currentPage,
        Integer totalPages,
        BigDecimal playedHours,
        Integer completionPercentage,
        String notes,
        String externalLink,
        String coverUrl,
        String source,
        String externalId,
        String mediaType,
        String originalTitle,
        String overview,
        Integer releaseYear,
        String backdropUrl,
        List<String> tags,
        Instant createdAt,
        Instant updatedAt
) {}
