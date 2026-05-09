package com.watchlistplus.service;

import com.watchlistplus.dto.FavoriteUpdateRequest;
import com.watchlistplus.dto.FromExternalItemRequest;
import com.watchlistplus.dto.StatusUpdateRequest;
import com.watchlistplus.dto.WatchItemRequest;
import com.watchlistplus.dto.WatchItemResponse;
import com.watchlistplus.entity.ItemStatus;
import com.watchlistplus.entity.ItemType;
import com.watchlistplus.entity.Tag;
import com.watchlistplus.entity.User;
import com.watchlistplus.entity.WatchItem;
import com.watchlistplus.exception.BadRequestException;
import com.watchlistplus.exception.NotFoundException;
import com.watchlistplus.external.tmdb.TmdbClient;
import com.watchlistplus.external.tmdb.dto.TmdbMediaItem;
import com.watchlistplus.repository.TagRepository;
import com.watchlistplus.repository.WatchItemRepository;
import jakarta.persistence.criteria.JoinType;
import java.math.BigDecimal;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class WatchItemService {
    private static final int MAX_TAGS_PER_ITEM = 12;

    private final WatchItemRepository watchItemRepository;
    private final TagRepository tagRepository;
    private final TmdbClient tmdbClient;

    public WatchItemService(WatchItemRepository watchItemRepository, TagRepository tagRepository, TmdbClient tmdbClient) {
        this.watchItemRepository = watchItemRepository;
        this.tagRepository = tagRepository;
        this.tmdbClient = tmdbClient;
    }

    @Transactional(readOnly = true)
    public List<WatchItemResponse> list(User user, ItemType type, ItemStatus status, Boolean favorite,
                                        BigDecimal minRating, String tag, String search, String sort) {
        validateFilters(minRating);
        if (type == null && status == null && favorite == null && minRating == null
                && (tag == null || tag.isBlank()) && (search == null || search.isBlank())) {
            return watchItemRepository.findByUser(user, resolveSort(sort)).stream()
                    .map(WatchItemMapper::toResponse)
                    .toList();
        }

        Specification<WatchItem> spec = belongsTo(user)
                .and(typeEquals(type))
                .and(statusEquals(status))
                .and(favoriteEquals(favorite))
                .and(minRatingAtLeast(minRating))
                .and(titleContains(search))
                .and(hasTag(tag));

        return watchItemRepository.findAll(spec, resolveSort(sort)).stream()
                .map(WatchItemMapper::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public WatchItemResponse get(User user, Long id) {
        return WatchItemMapper.toResponse(findOwned(user, id));
    }

    @Transactional
    public WatchItemResponse create(User user, WatchItemRequest request) {
        WatchItem item = new WatchItem();
        item.setUser(user);
        apply(item, request, user);
        return WatchItemMapper.toResponse(watchItemRepository.save(item));
    }

    @Transactional
    public WatchItemResponse createFromExternal(User user, FromExternalItemRequest request) {
        String source = request.source().trim().toUpperCase(Locale.ROOT);
        String mediaType = normalizeExternalMediaType(request.mediaType());
        if (!"TMDB".equals(source)) {
            throw new BadRequestException("Fonte externa nao suportada.");
        }
        if (watchItemRepository.existsByUserAndSourceAndExternalIdAndMediaType(user, source, request.externalId(), mediaType)) {
            throw new BadRequestException("Esse titulo ja esta na sua lista.");
        }

        TmdbMediaItem externalItem = tmdbClient.details(request.externalId(), mediaType);
        WatchItem item = new WatchItem();
        item.setUser(user);
        item.setTitle(externalItem.title());
        item.setType("TV".equals(mediaType) ? ItemType.SERIES : ItemType.MOVIE);
        item.setStatus(request.status());
        item.setCoverUrl(externalItem.posterUrl());
        item.setExternalLink(tmdbClient.externalLink(mediaType, request.externalId()));
        item.setNotes(blankToNull(externalItem.overview()));
        item.setSource(source);
        item.setExternalId(externalItem.externalId());
        item.setMediaType(mediaType);
        item.setOriginalTitle(externalItem.originalTitle());
        item.setOverview(externalItem.overview());
        item.setReleaseYear(externalItem.year());
        item.setBackdropUrl(externalItem.backdropUrl());
        return WatchItemMapper.toResponse(watchItemRepository.save(item));
    }

    @Transactional
    public WatchItemResponse update(User user, Long id, WatchItemRequest request) {
        WatchItem item = findOwned(user, id);
        apply(item, request, user);
        return WatchItemMapper.toResponse(watchItemRepository.save(item));
    }

    @Transactional
    public void delete(User user, Long id) {
        watchItemRepository.delete(findOwned(user, id));
    }

    @Transactional
    public WatchItemResponse updateFavorite(User user, Long id, FavoriteUpdateRequest request) {
        WatchItem item = findOwned(user, id);
        item.setFavorite(request.favorite());
        return WatchItemMapper.toResponse(item);
    }

    @Transactional
    public WatchItemResponse updateStatus(User user, Long id, StatusUpdateRequest request) {
        WatchItem item = findOwned(user, id);
        item.setStatus(request.status());
        return WatchItemMapper.toResponse(item);
    }

    private WatchItem findOwned(User user, Long id) {
        return watchItemRepository.findByIdAndUser(id, user)
                .orElseThrow(() -> new NotFoundException("Item nao encontrado."));
    }

    private void apply(WatchItem item, WatchItemRequest request, User user) {
        validateProgress(request);
        item.setTitle(request.title().trim());
        item.setType(request.type());
        item.setStatus(request.status());
        item.setRating(request.rating());
        item.setFavorite(request.favorite());
        item.setStartDate(request.startDate());
        item.setFinishDate(request.finishDate());
        item.setCurrentSeason(request.currentSeason());
        item.setCurrentEpisode(request.currentEpisode());
        item.setCurrentPage(request.currentPage());
        item.setTotalPages(request.totalPages());
        item.setPlayedHours(request.playedHours());
        item.setCompletionPercentage(request.completionPercentage());
        item.setNotes(blankToNull(request.notes()));
        item.setExternalLink(blankToNull(request.externalLink()));
        item.setCoverUrl(blankToNull(request.coverUrl()));
        item.setTags(resolveTags(user, request.tags()));
    }

    private void validateProgress(WatchItemRequest request) {
        if (request.currentPage() != null && request.totalPages() != null && request.currentPage() > request.totalPages()) {
            throw new BadRequestException("A pagina atual nao pode ser maior que o total de paginas.");
        }
        if (request.finishDate() != null && request.startDate() != null && request.finishDate().isBefore(request.startDate())) {
            throw new BadRequestException("A data de conclusao nao pode ser anterior a data de inicio.");
        }
    }

    private void validateFilters(BigDecimal minRating) {
        if (minRating != null && (minRating.compareTo(BigDecimal.ZERO) < 0 || minRating.compareTo(BigDecimal.TEN) > 0)) {
            throw new BadRequestException("A nota minima deve ficar entre 0 e 10.");
        }
    }

    private Set<Tag> resolveTags(User user, List<String> names) {
        Set<Tag> tags = new LinkedHashSet<>();
        if (names == null) {
            return tags;
        }
        names.stream()
                .filter(name -> name != null && !name.isBlank())
                .map(name -> name.trim().toLowerCase(Locale.ROOT))
                .distinct()
                .limit(MAX_TAGS_PER_ITEM)
                .forEach(name -> tags.add(tagRepository.findByUserAndNameIgnoreCase(user, name).orElseGet(() -> {
                    Tag tag = new Tag();
                    tag.setUser(user);
                    tag.setName(name);
                    return tagRepository.save(tag);
                })));
        return tags;
    }

    private String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private Specification<WatchItem> belongsTo(User user) {
        return (root, query, cb) -> cb.equal(root.get("user"), user);
    }

    private Specification<WatchItem> typeEquals(ItemType type) {
        return type == null ? null : (root, query, cb) -> cb.equal(root.get("type"), type);
    }

    private Specification<WatchItem> statusEquals(ItemStatus status) {
        return status == null ? null : (root, query, cb) -> cb.equal(root.get("status"), status);
    }

    private Specification<WatchItem> favoriteEquals(Boolean favorite) {
        return favorite == null ? null : (root, query, cb) -> cb.equal(root.get("favorite"), favorite);
    }

    private Specification<WatchItem> minRatingAtLeast(BigDecimal minRating) {
        return minRating == null ? null : (root, query, cb) -> cb.greaterThanOrEqualTo(root.get("rating"), minRating);
    }

    private Specification<WatchItem> titleContains(String search) {
        if (search == null || search.isBlank()) {
            return null;
        }
        String normalizedSearch = "%" + search.trim().toLowerCase(Locale.ROOT) + "%";
        return (root, query, cb) -> cb.like(cb.lower(root.get("title")), normalizedSearch);
    }

    private Specification<WatchItem> hasTag(String tag) {
        if (tag == null || tag.isBlank()) {
            return null;
        }
        String normalizedTag = tag.trim().toLowerCase(Locale.ROOT);
        return (root, query, cb) -> {
            query.distinct(true);
            return cb.equal(cb.lower(root.join("tags", JoinType.LEFT).get("name")), normalizedTag);
        };
    }

    private Sort resolveSort(String sort) {
        return switch (sort == null ? "updatedAt" : sort) {
            case "title" -> Sort.by(Sort.Direction.ASC, "title");
            case "createdAt" -> Sort.by(Sort.Direction.DESC, "createdAt");
            case "rating" -> Sort.by(Sort.Direction.DESC, "rating");
            default -> Sort.by(Sort.Direction.DESC, "updatedAt");
        };
    }

    private String normalizeExternalMediaType(String mediaType) {
        String normalized = mediaType == null ? "" : mediaType.trim().toUpperCase(Locale.ROOT);
        return switch (normalized) {
            case "MOVIE" -> "MOVIE";
            case "TV", "SERIES" -> "TV";
            default -> throw new BadRequestException("Tipo externo invalido. Use MOVIE ou TV.");
        };
    }
}
