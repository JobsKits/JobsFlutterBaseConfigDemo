package com.example.jobs_flutter_base_config_demo;

import android.os.Build;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

final class JobsNativeTextJava {
    private JobsNativeTextJava() {}

    static Map<String, Object> process(String text) {
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("language", "Java");
        result.put("system", "Android " + Build.VERSION.RELEASE);
        result.put("uppercase", text.toUpperCase(Locale.ROOT));
        result.put("utf8Bytes", text.getBytes(StandardCharsets.UTF_8).length);
        return result;
    }
}
