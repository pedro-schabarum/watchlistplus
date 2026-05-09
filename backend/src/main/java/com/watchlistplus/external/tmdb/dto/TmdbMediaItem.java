package com.watchlistplus.external.tmdb.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public record TmdbMediaItem(
        String externalId,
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
