package com.watchlistplus.repository;

import com.watchlistplus.entity.Tag;
import com.watchlistplus.entity.User;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TagRepository extends JpaRepository<Tag, Long> {
    Optional<Tag> findByUserAndNameIgnoreCase(User user, String name);
}
