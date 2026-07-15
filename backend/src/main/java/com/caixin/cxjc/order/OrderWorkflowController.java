package com.caixin.cxjc.order;

import com.caixin.cxjc.common.ApiResponse;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api")
public class OrderWorkflowController {
    private final OrderService orderService;

    public OrderWorkflowController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping("/orders/{id}/inbound")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> saveInbound(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.saveInbound(id, body));
    }

    @GetMapping("/orders/{id}/inbound")
    @PreAuthorize("@permissionService.has('order:view')")
    public ApiResponse<List<Map<String, Object>>> inbound(@PathVariable long id) {
        return ApiResponse.ok(orderService.children("biz_inbound", id));
    }

    @PostMapping("/orders/{id}/inspections")
    @PreAuthorize("@permissionService.has('inspection:write') or @permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> addInspection(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addInspection(id, body));
    }

    @PostMapping("/orders/{id}/shipping")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> addShipping(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addShipping(id, body));
    }

    @PostMapping("/orders/{id}/fees")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> addFee(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addFee(id, body));
    }

    @PostMapping("/orders/{id}/instructions")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> addInstruction(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addInstruction(id, body));
    }

    @PutMapping("/instructions/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateInstruction(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChildStatus("biz_instruction", id, body));
    }

    @PostMapping("/orders/{id}/exceptions")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> addException(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addException(id, body));
    }

    @PutMapping("/exceptions/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateException(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChildStatus("biz_exception_task", id, body));
    }

    @PostMapping("/orders/{id}/communications")
    @PreAuthorize("@permissionService.has('order:view')")
    public ApiResponse<Map<String, Object>> addCommunication(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addCommunication(id, body));
    }

    @PostMapping("/orders/{id}/files")
    @PreAuthorize("@permissionService.has('file:upload')")
    public ApiResponse<Map<String, Object>> addFileMeta(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addFileMeta(id, body));
    }
}
