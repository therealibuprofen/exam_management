package us.sep.common.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Web MVC 配置，用于配置静态资源访问
 */
@Configuration
public class WebMvcConfig implements WebMvcConfigurer {

    @Value("${file.storage.path:uploads}")
    private String storagePath;

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // 配置本地文件访问路径
        Path uploadPath = Paths.get(storagePath);
        // 如果是相对路径，转换为绝对路径
        if (!uploadPath.isAbsolute()) {
            uploadPath = Paths.get(System.getProperty("user.dir"), storagePath).toAbsolutePath();
        }
        String uploadPathStr = uploadPath.toString().replace("\\", "/");
        // 确保路径以 / 结尾
        if (!uploadPathStr.endsWith("/")) {
            uploadPathStr += "/";
        }
        registry.addResourceHandler("/api/files/**")
                .addResourceLocations("file:" + uploadPathStr);
    }
}

