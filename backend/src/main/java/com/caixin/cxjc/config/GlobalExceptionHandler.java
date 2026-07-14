package com.caixin.cxjc.config;

import com.caixin.cxjc.common.ApiResponse;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(Exception.class)
    public ApiResponse<Void> handle(Exception exception) {
        return ApiResponse.fail(exception.getMessage());
    }
}
