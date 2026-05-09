package com.watchlistplus.controller;

import com.watchlistplus.dto.ExploreResultResponse;
import com.watchlistplus.external.tmdb.TmdbService;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/explore")
public class ExploreController {
    private final TmdbService tmdbService;

    public ExploreController(TmdbService tmdbService) {
        this.tmdbService = tmdbService;
    }

    @GetMapping("/search")
    public List<ExploreResultResponse> search(
            @RequestParam String query,
            @RequestParam(defaultValue = "movie") String type
    ) {
        return tmdbService.search(query, type);
    }
}
