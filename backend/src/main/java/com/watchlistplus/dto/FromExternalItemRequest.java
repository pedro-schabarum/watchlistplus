package com.watchlistplus.dto;

import com.watchlistplus.entity.ItemStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record FromExternalItemRequest(
        @NotBlank String source,
        @NotBlank String externalId,
        @NotBlank String mediaType,
        @NotNull ItemStatus status
) {}
