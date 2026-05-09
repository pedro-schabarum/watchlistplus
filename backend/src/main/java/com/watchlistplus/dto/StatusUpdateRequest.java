package com.watchlistplus.dto;

import com.watchlistplus.entity.ItemStatus;
import jakarta.validation.constraints.NotNull;

public record StatusUpdateRequest(@NotNull ItemStatus status) {}
