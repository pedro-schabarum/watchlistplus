package com.watchlistplus.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public record ExploreResultResponse(
        String externalId,
        String source,
        String mediaType,
        String title,
        String originalTitle,
        String overview,
        LocalDate releaseDate,
        Integer year,
        String posterUrl,
        String backdropUrl,
        BigDecimal popularity,
        BigDecimal voteAverage
) {}
