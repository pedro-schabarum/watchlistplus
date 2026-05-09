package com.watchlistplus.external.tmdb;

import com.watchlistplus.exception.ExternalApiException;
import com.watchlistplus.external.tmdb.dto.TmdbMediaItem;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.util.UriComponentsBuilder;

@Component
public class TmdbClient {
    private static final String API_BASE_URL = "https://api.themoviedb.org/3";
    private static final String WEB_BASE_URL = "https://www.themoviedb.org";
    private static final String IMAGE_BASE_URL = "https://image.tmdb.org/t/p";

    private final RestClient restClient;
    private final String apiKey;

    public TmdbClient(RestClient.Builder restClientBuilder, @Value("${app.tmdb.api-key:}") String apiKey) {
        this.restClient = restClientBuilder.build();
        this.apiKey = apiKey == null ? "" : apiKey.trim();
    }

    public List<TmdbMediaItem> search(String query, String type) {
        requireApiKey();
        String normalizedType = normalizeType(type);
        if ("all".equals(normalizedType)) {
            return searchMulti(query);
        }
        Map<String, Object> body = get("/search/" + normalizedType, Map.of("query", query));
        return results(body).stream()
                .map(result -> toMediaItem(result, normalizedType))
                .filter(Objects::nonNull)
                .toList();
    }

    public TmdbMediaItem details(String externalId, String mediaType) {
        requireApiKey();
        String normalizedType = normalizeType(mediaType);
        if ("all".equals(normalizedType)) {
            throw new ExternalApiException("Informe MOVIE ou TV para adicionar um titulo.");
        }
        Map<String, Object> body = get("/" + normalizedType + "/" + externalId, Map.of());
        TmdbMediaItem item = toMediaItem(body, normalizedType);
        if (item == null) {
            throw new ExternalApiException("Titulo nao encontrado na TMDb.");
        }
        return item;
    }

    public String externalLink(String mediaType, String externalId) {
        return WEB_BASE_URL + "/" + normalizeType(mediaType) + "/" + externalId;
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> get(String path, Map<String, String> query) {
        try {
            UriComponentsBuilder builder = UriComponentsBuilder
                    .fromUriString(API_BASE_URL + path)
                    .queryParam("api_key", apiKey)
                    .queryParam("language", "pt-BR");
            query.forEach(builder::queryParam);
            return restClient.get()
                    .uri(builder.build().encode().toUri())
                    .retrieve()
                    .body(Map.class);
        } catch (RuntimeException exception) {
            throw new ExternalApiException("Nao foi possivel consultar a TMDb agora.");
        }
    }

    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> results(Map<String, Object> body) {
        Object results = body == null ? null : body.get("results");
        if (results instanceof List<?> list) {
            return list.stream()
                    .filter(Map.class::isInstance)
                    .map(value -> (Map<String, Object>) value)
                    .toList();
        }
        return List.of();
    }

    private List<TmdbMediaItem> searchMulti(String query) {
        Map<String, Object> body = get("/search/multi", Map.of("query", query));
        return results(body).stream()
                .map(result -> toMediaItem(result, stringValue(result.get("media_type"))))
                .filter(Objects::nonNull)
                .toList();
    }

    private TmdbMediaItem toMediaItem(Map<String, Object> json, String mediaType) {
        String normalizedType = normalizeType(mediaType);
        if (!"movie".equals(normalizedType) && !"tv".equals(normalizedType)) {
            return null;
        }
        String title = "movie".equals(normalizedType) ? stringValue(json.get("title")) : stringValue(json.get("name"));
        String originalTitle = "movie".equals(normalizedType)
                ? stringValue(json.get("original_title"))
                : stringValue(json.get("original_name"));
        LocalDate date = parseDate("movie".equals(normalizedType) ? json.get("release_date") : json.get("first_air_date"));
        return new TmdbMediaItem(
                stringValue(json.get("id")),
                normalizedType.toUpperCase(Locale.ROOT),
                title == null || title.isBlank() ? originalTitle : title,
                originalTitle,
                stringValue(json.get("overview")),
                date,
                date == null ? null : date.getYear(),
                imageUrl("w500", stringValue(json.get("poster_path"))),
                imageUrl("w780", stringValue(json.get("backdrop_path"))),
                decimalValue(json.get("popularity")),
                decimalValue(json.get("vote_average"))
        );
    }

    private String normalizeType(String type) {
        if (type == null || type.isBlank()) {
            return "movie";
        }
        String normalized = type.trim().toLowerCase(Locale.ROOT);
        return switch (normalized) {
            case "movie", "movies", "filme", "filmes" -> "movie";
            case "tv", "series", "serie", "série", "séries" -> "tv";
            case "all", "todos" -> "all";
            default -> throw new ExternalApiException("Tipo de midia invalido. Use movie, tv ou all.");
        };
    }

    private void requireApiKey() {
        if (apiKey.isBlank()) {
            throw new ExternalApiException("TMDB_API_KEY nao configurada no backend.");
        }
    }

    private String imageUrl(String size, String path) {
        return path == null || path.isBlank() ? null : IMAGE_BASE_URL + "/" + size + path;
    }

    private String stringValue(Object value) {
        return value == null ? null : String.valueOf(value);
    }

    private BigDecimal decimalValue(Object value) {
        if (value instanceof Number number) {
            return BigDecimal.valueOf(number.doubleValue());
        }
        return value == null ? null : new BigDecimal(String.valueOf(value));
    }

    private LocalDate parseDate(Object value) {
        String date = stringValue(value);
        if (date == null || date.isBlank()) {
            return null;
        }
        return LocalDate.parse(date);
    }
}
