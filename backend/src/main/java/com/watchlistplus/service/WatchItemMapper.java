package com.watchlistplus.service;

import com.watchlistplus.dto.UserResponse;
import com.watchlistplus.dto.WatchItemResponse;
import com.watchlistplus.entity.Tag;
import com.watchlistplus.entity.User;
import com.watchlistplus.entity.WatchItem;
import java.util.Comparator;
import java.util.List;

public final class WatchItemMapper {
    private WatchItemMapper() {}

    public static UserResponse toUserResponse(User user) {
        return new UserResponse(user.getId(), user.getName(), user.getEmail(), user.getCreatedAt());
    }

    public static WatchItemResponse toResponse(WatchItem item) {
        List<String> tags = item.getTags().stream()
                .map(Tag::getName)
                .sorted(Comparator.naturalOrder())
                .toList();
        return new WatchItemResponse(
                item.getId(),
                item.getTitle(),
                item.getType(),
                item.getStatus(),
                item.getRating(),
                item.isFavorite(),
                item.getStartDate(),
                item.getFinishDate(),
                item.getCurrentSeason(),
                item.getCurrentEpisode(),
                item.getCurrentPage(),
                item.getTotalPages(),
                item.getPlayedHours(),
                item.getCompletionPercentage(),
                item.getNotes(),
                item.getExternalLink(),
                item.getCoverUrl(),
                item.getSource(),
                item.getExternalId(),
                item.getMediaType(),
                item.getOriginalTitle(),
                item.getOverview(),
                item.getReleaseYear(),
                item.getBackdropUrl(),
                tags,
                item.getCreatedAt(),
                item.getUpdatedAt()
        );
    }
}
