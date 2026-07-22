package com.caixin.cxjc.file;

import com.caixin.cxjc.common.ApiResponse;
import com.caixin.cxjc.security.CurrentUserHolder;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.nio.file.Path;
import java.time.LocalDate;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/files")
public class FileController {
    private final JdbcTemplate jdbcTemplate;
    private final FileStorageService fileStorageService;

    public FileController(JdbcTemplate jdbcTemplate, FileStorageService fileStorageService) {
        this.jdbcTemplate = jdbcTemplate;
        this.fileStorageService = fileStorageService;
    }

    @PostMapping("/upload")
    @PreAuthorize("@permissionService.has('file:upload') or hasRole('HUATONG')")
    public ApiResponse<Map<String, Object>> upload(
        @RequestParam long orderId,
        @RequestParam(defaultValue = "单据") String bizType,
        @RequestParam(defaultValue = "其他附件") String fileType,
        @RequestParam("file") MultipartFile file
    ) throws Exception {
        if (file.isEmpty()) {
            throw new IllegalArgumentException("上传文件不能为空");
        }
        String originalName = file.getOriginalFilename() == null ? "unknown" : Path.of(file.getOriginalFilename()).getFileName().toString();
        String extension = extension(originalName);
        String storedName = UUID.randomUUID() + extension;
        String storagePath = fileStorageService.save(
            Path.of("orders", String.valueOf(orderId), LocalDate.now().toString(), storedName).toString().replace("\\", "/"),
            file
        );
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement ps = connection.prepareStatement("""
                insert into biz_file (order_id, biz_type, file_type, original_name, storage_path, storage_provider, file_size, content_type, uploaded_by)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?)
                """, Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1, orderId);
            ps.setString(2, bizType);
            ps.setString(3, fileType);
            ps.setString(4, originalName);
            ps.setString(5, storagePath);
            ps.setString(6, fileStorageService.provider());
            ps.setLong(7, file.getSize());
            ps.setString(8, file.getContentType());
            ps.setString(9, CurrentUserHolder.username());
            return ps;
        }, keyHolder);
        long id = keyHolder.getKey().longValue();
        jdbcTemplate.update(
            "insert into biz_operation_log (order_id, action, content, operator) values (?, ?, ?, ?)",
            orderId,
            "上传文件",
            originalName,
            CurrentUserHolder.username()
        );
        if ("照片".equals(bizType)) {
            jdbcTemplate.update(
                """
                update biz_instruction
                set status = '已上传照片'
                where order_id = ?
                  and (
                    instruction_type = '拍照要求'
                    or instruction_type = 'PHOTO_REQUEST'
                    or content like '%拍照%'
                    or content like '%照片%'
                    or acceptance_criteria like '%拍照%'
                    or acceptance_criteria like '%照片%'
                  )
                  and status <> '已上传照片'
                """,
                orderId
            );
            jdbcTemplate.update(
                "insert into biz_operation_log (order_id, action, content, operator) values (?, ?, ?, ?)",
                orderId,
                "上传拍照照片",
                fileType + "：" + originalName,
                CurrentUserHolder.username()
            );
        }
        return ApiResponse.ok(jdbcTemplate.queryForMap("select * from biz_file where id = ?", id));
    }

    @GetMapping("/{id}/download")
    @PreAuthorize("@permissionService.has('file:download')")
    public void download(@PathVariable long id, HttpServletResponse response) throws IOException {
        outputFile(id, response, true);
    }

    @GetMapping("/{id}/preview")
    @PreAuthorize("@permissionService.has('file:download')")
    public void preview(@PathVariable long id, HttpServletResponse response) throws IOException {
        outputFile(id, response, false);
    }

    private void outputFile(long id, HttpServletResponse response, boolean attachment) throws IOException {
        Map<String, Object> row = jdbcTemplate.queryForMap("select * from biz_file where id = ? and deleted = 0", id);
        String originalName = String.valueOf(row.get("original_name"));
        String contentType = row.get("content_type") == null ? "application/octet-stream" : String.valueOf(row.get("content_type"));
        response.setContentType(contentType);
        response.setHeader(
            "Content-Disposition",
            (attachment ? "attachment" : "inline") + "; filename*=UTF-8''" + URLEncoder.encode(originalName, java.nio.charset.StandardCharsets.UTF_8)
        );
        try {
            StoredFile storedFile = fileStorageService.load(String.valueOf(row.get("storage_path")), contentType);
            try (InputStream inputStream = storedFile.inputStream()) {
                inputStream.transferTo(response.getOutputStream());
            }
        } catch (Exception exception) {
            throw new IOException("读取文件失败", exception);
        }
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("@permissionService.has('file:upload')")
    public ApiResponse<Void> delete(@PathVariable long id) {
        jdbcTemplate.update("update biz_file set deleted = 1 where id = ?", id);
        return ApiResponse.ok(null);
    }

    private String extension(String fileName) {
        int index = fileName.lastIndexOf('.');
        if (index < 0 || index == fileName.length() - 1) {
            return "";
        }
        return fileName.substring(index);
    }
}
