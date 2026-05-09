package com.watchlistplus.dto;

import com.watchlistplus.entity.ItemStatus;
import com.watchlistplus.entity.ItemType;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.hibernate.validator.constraints.URL;

public record WatchItemRequest(
        @NotBlank @Size(max = 220) String title,
        @NotNull ItemType type,
        @NotNull ItemStatus status,
        @DecimalMin("0.0") @DecimalMax("10.0") BigDecimal rating,
        boolean favorite,
        LocalDate startDate,
        LocalDate finishDate,
        @Min(0) Integer currentSeason,
        @Min(0) Integer currentEpisode,
        @Min(0) Integer currentPage,
        @Min(0) Integer totalPages,
        @DecimalMin("0.0") BigDecimal playedHours,
        @Min(0) @Max(100) Integer completionPercentage,
        @Size(max = 3000) String notes,
        @Size(max = 700) @URL String externalLink,
        @Size(max = 700) @URL String coverUrl,
        @Size(max = 12) List<@Size(max = 40) String> tags
) {}
