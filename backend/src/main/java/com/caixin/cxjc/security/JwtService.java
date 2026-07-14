package com.caixin.cxjc.security;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;

@Service
public class JwtService {
    private static final ObjectMapper OBJECT_MAPPER = new ObjectMapper();
    private final byte[] secret;
    private final long expireSeconds;

    public JwtService(
        @Value("${cxjc.security.jwt-secret}") String secret,
        @Value("${cxjc.security.jwt-expire-hours}") long expireHours
    ) {
        this.secret = secret.getBytes(StandardCharsets.UTF_8);
        this.expireSeconds = expireHours * 3600;
    }

    public String createToken(CurrentUser user) {
        long now = Instant.now().getEpochSecond();
        Map<String, Object> header = Map.of("alg", "HS256", "typ", "JWT");
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("sub", user.username());
        payload.put("uid", user.id());
        payload.put("realName", user.realName());
        payload.put("role", user.roleCode());
        payload.put("iat", now);
        payload.put("exp", now + expireSeconds);
        String headerPart = encodeJson(header);
        String payloadPart = encodeJson(payload);
        String signature = sign(headerPart + "." + payloadPart);
        return headerPart + "." + payloadPart + "." + signature;
    }

    public CurrentUser parseToken(String token) {
        String[] parts = token.split("\\.");
        if (parts.length != 3) {
            throw new IllegalArgumentException("无效登录凭证");
        }
        String signed = parts[0] + "." + parts[1];
        if (!constantTimeEquals(sign(signed), parts[2])) {
            throw new IllegalArgumentException("登录凭证签名错误");
        }
        Map<String, Object> payload = readJson(parts[1]);
        long exp = Long.parseLong(String.valueOf(payload.get("exp")));
        if (Instant.now().getEpochSecond() > exp) {
            throw new IllegalArgumentException("登录凭证已过期");
        }
        return new CurrentUser(
            Long.parseLong(String.valueOf(payload.get("uid"))),
            String.valueOf(payload.get("sub")),
            String.valueOf(payload.get("realName")),
            String.valueOf(payload.get("role"))
        );
    }

    private String encodeJson(Map<String, Object> value) {
        try {
            return Base64.getUrlEncoder().withoutPadding().encodeToString(OBJECT_MAPPER.writeValueAsBytes(value));
        } catch (Exception exception) {
            throw new IllegalStateException("生成登录凭证失败", exception);
        }
    }

    private Map<String, Object> readJson(String value) {
        try {
            byte[] bytes = Base64.getUrlDecoder().decode(value);
            return OBJECT_MAPPER.readValue(bytes, new TypeReference<>() {});
        } catch (Exception exception) {
            throw new IllegalArgumentException("读取登录凭证失败", exception);
        }
    }

    private String sign(String value) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret, "HmacSHA256"));
            return Base64.getUrlEncoder().withoutPadding().encodeToString(mac.doFinal(value.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception exception) {
            throw new IllegalStateException("签名登录凭证失败", exception);
        }
    }

    private boolean constantTimeEquals(String left, String right) {
        return MessageDigestHolder.equals(left.getBytes(StandardCharsets.UTF_8), right.getBytes(StandardCharsets.UTF_8));
    }

    private static final class MessageDigestHolder {
        private static boolean equals(byte[] left, byte[] right) {
            return java.security.MessageDigest.isEqual(left, right);
        }
    }
}
