package com.caixin.cxjc.file;

import java.io.InputStream;

public record StoredFile(InputStream inputStream, long size, String contentType) {
}
