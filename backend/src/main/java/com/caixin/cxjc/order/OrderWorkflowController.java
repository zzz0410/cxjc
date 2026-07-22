package com.caixin.cxjc.order;

import com.caixin.cxjc.common.ApiResponse;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.DeleteMapping;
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
        return ApiResponse.ok(orderService.updateChild("biz_instruction", id, body));
    }

    @DeleteMapping("/instructions/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteInstruction(@PathVariable long id) {
        orderService.deleteChild("biz_instruction", id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/orders/{id}/exceptions")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> addException(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addException(id, body));
    }

    @PutMapping("/exceptions/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateException(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_exception_task", id, body));
    }

    @DeleteMapping("/exceptions/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteException(@PathVariable long id) {
        orderService.deleteChild("biz_exception_task", id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/orders/{id}/communications")
    @PreAuthorize("@permissionService.has('order:view')")
    public ApiResponse<Map<String, Object>> addCommunication(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addCommunication(id, body));
    }

    @PutMapping("/communications/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateCommunication(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_communication", id, body));
    }

    @DeleteMapping("/communications/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteCommunication(@PathVariable long id) {
        orderService.deleteChild("biz_communication", id);
        return ApiResponse.ok(null);
    }

    @PostMapping("/orders/{id}/files")
    @PreAuthorize("@permissionService.has('file:upload')")
    public ApiResponse<Map<String, Object>> addFileMeta(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.addFileMeta(id, body));
    }

    @PutMapping("/fees/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateFee(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_fee", id, body));
    }

    @DeleteMapping("/fees/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteFee(@PathVariable long id) {
        orderService.deleteChild("biz_fee", id);
        return ApiResponse.ok(null);
    }

    @PutMapping("/files/{id}")
    @PreAuthorize("@permissionService.has('file:upload')")
    public ApiResponse<Map<String, Object>> updateFile(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_file", id, body));
    }

    @PutMapping("/inbound/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateInbound(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_inbound", id, body));
    }

    @DeleteMapping("/inbound/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteInbound(@PathVariable long id) {
        orderService.deleteChild("biz_inbound", id);
        return ApiResponse.ok(null);
    }

    @PutMapping("/inspections/{id}")
    @PreAuthorize("@permissionService.has('inspection:write') or @permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateInspection(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_inspection", id, body));
    }

    @DeleteMapping("/inspections/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteInspection(@PathVariable long id) {
        orderService.deleteChild("biz_inspection", id);
        return ApiResponse.ok(null);
    }

    @PutMapping("/shipping/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Map<String, Object>> updateShipping(@PathVariable long id, @RequestBody Map<String, Object> body) {
        return ApiResponse.ok(orderService.updateChild("biz_shipping", id, body));
    }

    @DeleteMapping("/shipping/{id}")
    @PreAuthorize("@permissionService.has('order:write')")
    public ApiResponse<Void> deleteShipping(@PathVariable long id) {
        orderService.deleteChild("biz_shipping", id);
        return ApiResponse.ok(null);
    }
}
