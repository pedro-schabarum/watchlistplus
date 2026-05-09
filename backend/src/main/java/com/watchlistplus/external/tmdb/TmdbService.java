package com.watchlistplus.external.tmdb;

import com.watchlistplus.dto.ExploreResultResponse;
import com.watchlistplus.exception.BadRequestException;
import java.util.List;
import org.springframework.stereotype.Service;

@Service
public class TmdbService {
    private final TmdbClient tmdbClient;

    public TmdbService(TmdbClient tmdbClient) {
        this.tmdbClient = tmdbClient;
    }

    public List<ExploreResultResponse> search(String query, String type) {
        if (query == null || query.trim().length() < 2) {
            throw new BadRequestException("Digite pelo menos 2 caracteres para pesquisar.");
        }
        return tmdbClient.search(query.trim(), type).stream()
                .map(item -> new ExploreResultResponse(
                        item.externalId(),
                        "TMDB",
                        item.mediaType(),
                        item.title(),
                        item.originalTitle(),
                        item.overview(),
                        item.releaseDate(),
                        item.year(),
                        item.posterUrl(),
                        item.backdropUrl(),
                        item.popularity(),
                        item.voteAverage()
                ))
                .toList();
    }
}
