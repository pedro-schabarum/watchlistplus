package com.watchlistplus.controller;

import com.watchlistplus.dto.FavoriteUpdateRequest;
import com.watchlistplus.dto.FromExternalItemRequest;
import com.watchlistplus.dto.StatusUpdateRequest;
import com.watchlistplus.dto.WatchItemRequest;
import com.watchlistplus.dto.WatchItemResponse;
import com.watchlistplus.entity.ItemStatus;
import com.watchlistplus.entity.ItemType;
import com.watchlistplus.security.CurrentUser;
import com.watchlistplus.service.WatchItemService;
import jakarta.validation.Valid;
import java.math.BigDecimal;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/items")
public class ItemController {
    private final WatchItemService watchItemService;

    public ItemController(WatchItemService watchItemService) {
        this.watchItemService = watchItemService;
    }

    @GetMapping
    public List<WatchItemResponse> list(
            @AuthenticationPrincipal CurrentUser currentUser,
            @RequestParam(required = false) ItemType type,
            @RequestParam(required = false) ItemStatus status,
            @RequestParam(required = false) Boolean favorite,
            @RequestParam(required = false) BigDecimal minRating,
            @RequestParam(required = false) String tag,
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String sort
    ) {
        return watchItemService.list(currentUser.user(), type, status, favorite, minRating, tag, search, sort);
    }

    @GetMapping("/{id}")
    public WatchItemResponse get(@AuthenticationPrincipal CurrentUser currentUser, @PathVariable Long id) {
        return watchItemService.get(currentUser.user(), id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public WatchItemResponse create(@AuthenticationPrincipal CurrentUser currentUser,
                                    @Valid @RequestBody WatchItemRequest request) {
        return watchItemService.create(currentUser.user(), request);
    }

    @PostMapping("/from-external")
    @ResponseStatus(HttpStatus.CREATED)
    public WatchItemResponse createFromExternal(@AuthenticationPrincipal CurrentUser currentUser,
                                                @Valid @RequestBody FromExternalItemRequest request) {
        return watchItemService.createFromExternal(currentUser.user(), request);
    }

    @PutMapping("/{id}")
    public WatchItemResponse update(@AuthenticationPrincipal CurrentUser currentUser,
                                    @PathVariable Long id,
                                    @Valid @RequestBody WatchItemRequest request) {
        return watchItemService.update(currentUser.user(), id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@AuthenticationPrincipal CurrentUser currentUser, @PathVariable Long id) {
        watchItemService.delete(currentUser.user(), id);
    }

    @PatchMapping("/{id}/favorite")
    public WatchItemResponse updateFavorite(@AuthenticationPrincipal CurrentUser currentUser,
                                            @PathVariable Long id,
                                            @Valid @RequestBody FavoriteUpdateRequest request) {
        return watchItemService.updateFavorite(currentUser.user(), id, request);
    }

    @PatchMapping("/{id}/status")
    public WatchItemResponse updateStatus(@AuthenticationPrincipal CurrentUser currentUser,
                                          @PathVariable Long id,
                                          @Valid @RequestBody StatusUpdateRequest request) {
        return watchItemService.updateStatus(currentUser.user(), id, request);
    }
}
