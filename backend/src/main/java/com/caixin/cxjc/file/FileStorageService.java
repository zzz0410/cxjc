package com.caixin.cxjc.file;

import io.minio.BucketExistsArgs;
import io.minio.GetObjectArgs;
import io.minio.MakeBucketArgs;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

@Service
public class FileStorageService {
    private final String provider;
    private final Path localRoot;
    private final String endpoint;
    private final String accessKey;
    private final String secretKey;
    private final String bucket;

    public FileStorageService(
        @Value("${cxjc.storage.provider:local}") String provider,
        @Value("${cxjc.storage.local-dir:./uploads}") String localDir,
        @Value("${cxjc.storage.minio.endpoint:http://localhost:9000}") String endpoint,
        @Value("${cxjc.storage.minio.access-key:minioadmin}") String accessKey,
        @Value("${cxjc.storage.minio.secret-key:minioadmin}") String secretKey,
        @Value("${cxjc.storage.minio.bucket:cxjc}") String bucket
    ) {
        this.provider = provider;
        this.localRoot = Path.of(localDir).toAbsolutePath().normalize();
        this.endpoint = endpoint;
        this.accessKey = accessKey;
        this.secretKey = secretKey;
        this.bucket = bucket;
    }

    public String provider() {
        return provider;
    }

    public String save(String objectName, MultipartFile file) throws Exception {
        if ("minio".equalsIgnoreCase(provider)) {
            MinioClient client = minioClient();
            ensureBucket(client);
            client.putObject(PutObjectArgs.builder()
                .bucket(bucket)
                .object(objectName)
                .stream(file.getInputStream(), file.getSize(), -1)
                .contentType(file.getContentType())
                .build());
            return objectName;
        }
        Path target = localRoot.resolve(objectName).normalize();
        if (!target.startsWith(localRoot)) {
            throw new IllegalArgumentException("非法文件路径");
        }
        Files.createDirectories(target.getParent());
        Files.copy(file.getInputStream(), target, StandardCopyOption.REPLACE_EXISTING);
        return localRoot.relativize(target).toString().replace("\\", "/");
    }

    public StoredFile load(String storagePath, String contentType) throws Exception {
        if ("minio".equalsIgnoreCase(provider)) {
            return new StoredFile(
                minioClient().getObject(GetObjectArgs.builder().bucket(bucket).object(storagePath).build()),
                -1,
                contentType
            );
        }
        Path file = localRoot.resolve(storagePath).normalize();
        if (!file.startsWith(localRoot) || !Files.exists(file)) {
            throw new IllegalArgumentException("文件不存在");
        }
        return new StoredFile(Files.newInputStream(file), Files.size(file), contentType);
    }

    private MinioClient minioClient() {
        return MinioClient.builder()
            .endpoint(endpoint)
            .credentials(accessKey, secretKey)
            .build();
    }

    private void ensureBucket(MinioClient client) throws Exception {
        boolean exists = client.bucketExists(BucketExistsArgs.builder().bucket(bucket).build());
        if (!exists) {
            client.makeBucket(MakeBucketArgs.builder().bucket(bucket).build());
        }
    }
}
