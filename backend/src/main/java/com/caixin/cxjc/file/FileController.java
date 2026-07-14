package com.caixin.cxjc.file;

import com.caixin.cxjc.common.ApiResponse;
import com.caixin.cxjc.security.CurrentUserHolder;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Value;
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
import java.net.URLEncoder;
import java.sql.PreparedStatement;
import java.sql.Statement;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/files")
public class FileController {
    private final JdbcTemplate jdbcTemplate;
    private final Path uploadRoot;

    public FileController(JdbcTemplate jdbcTemplate, @Value("${cxjc.upload-dir}") String uploadDir) {
        this.jdbcTemplate = jdbcTemplate;
        this.uploadRoot = Path.of(uploadDir).toAbsolutePath().normalize();
    }

    @PostMapping("/upload")
    @PreAuthorize("hasAnyRole('ADMIN','SERVICE','INSPECTION')")
    public ApiResponse<Map<String, Object>> upload(
        @RequestParam long orderId,
        @RequestParam(defaultValue = "单据") String bizType,
        @RequestParam(defaultValue = "其他附件") String fileType,
        @RequestParam("file") MultipartFile file
    ) throws IOException {
        if (file.isEmpty()) {
            throw new IllegalArgumentException("上传文件不能为空");
        }
        String originalName = file.getOriginalFilename() == null ? "unknown" : Path.of(file.getOriginalFilename()).getFileName().toString();
        String extension = extension(originalName);
        String storedName = UUID.randomUUID() + extension;
        Path relativeDir = Path.of("orders", String.valueOf(orderId), LocalDate.now().toString());
        Path targetDir = uploadRoot.resolve(relativeDir).normalize();
        Files.createDirectories(targetDir);
        Path target = targetDir.resolve(storedName).normalize();
        if (!target.startsWith(uploadRoot)) {
            throw new IllegalArgumentException("非法文件路径");
        }
        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        String storagePath = uploadRoot.relativize(target).toString().replace("\\", "/");
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement ps = connection.prepareStatement("""
                insert into biz_file (order_id, biz_type, file_type, original_name, storage_path, file_size, content_type, uploaded_by)
                values (?, ?, ?, ?, ?, ?, ?, ?)
                """, Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1, orderId);
            ps.setString(2, bizType);
            ps.setString(3, fileType);
            ps.setString(4, originalName);
            ps.setString(5, storagePath);
            ps.setLong(6, file.getSize());
            ps.setString(7, file.getContentType());
            ps.setString(8, CurrentUserHolder.username());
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
        return ApiResponse.ok(jdbcTemplate.queryForMap("select * from biz_file where id = ?", id));
    }

    @GetMapping("/{id}/download")
    @PreAuthorize("hasAnyRole('ADMIN','SERVICE','HUATONG','INSPECTION')")
    public void download(@PathVariable long id, HttpServletResponse response) throws IOException {
        Map<String, Object> row = jdbcTemplate.queryForMap("select * from biz_file where id = ? and deleted = 0", id);
        Path file = uploadRoot.resolve(String.valueOf(row.get("storage_path"))).normalize();
        if (!file.startsWith(uploadRoot) || !Files.exists(file)) {
            throw new IllegalArgumentException("文件不存在");
        }
        String originalName = String.valueOf(row.get("original_name"));
        response.setContentType(row.get("content_type") == null ? "application/octet-stream" : String.valueOf(row.get("content_type")));
        response.setHeader(
            "Content-Disposition",
            "attachment; filename*=UTF-8''" + URLEncoder.encode(originalName, java.nio.charset.StandardCharsets.UTF_8)
        );
        Files.copy(file, response.getOutputStream());
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN','SERVICE')")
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
