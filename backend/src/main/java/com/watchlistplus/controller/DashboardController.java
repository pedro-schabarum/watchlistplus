package com.watchlistplus.controller;

import com.watchlistplus.dto.DashboardSummaryResponse;
import com.watchlistplus.security.CurrentUser;
import com.watchlistplus.service.DashboardService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/dashboard")
public class DashboardController {
    private final DashboardService dashboardService;

    public DashboardController(DashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping("/summary")
    public DashboardSummaryResponse summary(@AuthenticationPrincipal CurrentUser currentUser) {
        return dashboardService.summary(currentUser.user());
    }
}
