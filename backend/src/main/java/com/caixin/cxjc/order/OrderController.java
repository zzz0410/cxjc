package com.caixin.cxjc.order;

import com.caixin.cxjc.common.ApiResponse;
import com.caixin.cxjc.common.PageResult;
import jakarta.validation.constraints.Min;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/orders")
public class OrderController {
    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @GetMapping
    @PreAuthorize("@permissionService.has('order:view')")
    public ApiResponse<PageResult<Map<String, Object>>> list(
        @RequestParam(defaultValue = "") String keyword,
        @RequestParam(defaultValue = "") String status,
        @RequestParam(defaultValue = "") String riskLevel,
        @RequestParam(defaultValue = "1") @Min(1) int page,
        @RequestParam(defaultValue = "10") @Min(1) int size
    ) {
        return ApiResponse.ok(orderService.list(keyword, status, riskLevel, page, size));
    }

    @PostMapping
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> create(@RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.create(body));
    }

    @GetMapping("/{id}")
    @PreAuthorize("@permissionService.has('order:view')")
    public ApiResponse<Map<String, Object>> detail(@PathVariable long id) {
        return ApiResponse.ok(orderService.detail(id));
    }

    @PutMapping("/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> update(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.update(id, body));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> delete(@PathVariable long id) {
        orderService.delete(id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/{id}/lock")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> lock(@PathVariable long id) {
        return ApiResponse.ok(orderService.setShippingLocked(id, true));
    }

    @PostMapping("/{id}/unlock")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> unlock(@PathVariable long id) {
        return ApiResponse.ok(orderService.setShippingLocked(id, false));
    }

    @GetMapping("/{id}/export")
    @PreAuthorize("@permissionService.has('order:view')")
    public void export(@PathVariable long id, HttpServletResponse response) {
        orderService.exportOrder(id, response);
    }

    @GetMapping("/{id}/export/excel")
    @PreAuthorize("@permissionService.has('order:view')")
    public void exportExcel(@PathVariable long id, HttpServletResponse response) {
        orderService.exportOrderExcel(id, response);
    }

    @GetMapping("/{id}/export/pdf")
    @PreAuthorize("@permissionService.has('order:view')")
    public void exportPdf(@PathVariable long id, HttpServletResponse response) {
        orderService.exportOrderPdf(id, response);
    }
}
