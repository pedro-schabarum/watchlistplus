package com.watchlistplus.service;

import com.watchlistplus.dto.AuthResponse;
import com.watchlistplus.dto.LoginRequest;
import com.watchlistplus.dto.RegisterRequest;
import com.watchlistplus.entity.User;
import com.watchlistplus.exception.BadRequestException;
import com.watchlistplus.repository.UserRepository;
import com.watchlistplus.security.CurrentUser;
import com.watchlistplus.security.JwtService;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    public AuthService(UserRepository userRepository, PasswordEncoder passwordEncoder,
                       AuthenticationManager authenticationManager, JwtService jwtService) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String email = request.email().trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new BadRequestException("Este e-mail já está cadastrado.");
        }
        User user = new User();
        user.setName(request.name().trim());
        user.setEmail(email);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        User saved = userRepository.save(user);
        CurrentUser currentUser = new CurrentUser(saved);
        return new AuthResponse(jwtService.generateToken(currentUser), WatchItemMapper.toUserResponse(saved));
    }

    public AuthResponse login(LoginRequest request) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.email().trim().toLowerCase(), request.password()));
        User user = userRepository.findByEmailIgnoreCase(request.email())
                .orElseThrow(() -> new BadRequestException("Usuário não encontrado."));
        CurrentUser currentUser = new CurrentUser(user);
        return new AuthResponse(jwtService.generateToken(currentUser), WatchItemMapper.toUserResponse(user));
    }
}
