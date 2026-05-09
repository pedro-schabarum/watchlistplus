package com.watchlistplus.dto;

import jakarta.validation.constraints.NotNull;

public record FavoriteUpdateRequest(@NotNull Boolean favorite) {}
