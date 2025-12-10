package us.sep.common.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;

/**
 * 本地文件存储服务
 */
@Service
public class LocalFileStorageService {

    @Value("${file.storage.path:uploads}")
    private String storagePath;

    @Value("${file.storage.url-prefix:/api/files}")
    private String urlPrefix;

    /**
     * 上传文件到本地存储
     * @param file 文件
     * @param fileName 文件名
     * @return 文件访问 URL
     */
    public String uploadFile(MultipartFile file, String fileName) throws IOException {
        // 确保存储目录存在
        Path uploadPath = Paths.get(storagePath);
        // 如果是相对路径，转换为绝对路径（相对于项目根目录）
        if (!uploadPath.isAbsolute()) {
            uploadPath = Paths.get(System.getProperty("user.dir"), storagePath).toAbsolutePath();
        }
        if (!Files.exists(uploadPath)) {
            Files.createDirectories(uploadPath);
        }

        // 保存文件
        Path filePath = uploadPath.resolve(fileName);
        Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);

        // 返回访问 URL
        return urlPrefix + "/" + fileName;
    }

    /**
     * 删除文件
     * @param fileUrl 文件 URL
     */
    public void deleteFile(String fileUrl) {
        try {
            // 从 URL 中提取文件名
            String fileName = fileUrl.replace(urlPrefix + "/", "");
            Path uploadPath = Paths.get(storagePath);
            // 如果是相对路径，转换为绝对路径
            if (!uploadPath.isAbsolute()) {
                uploadPath = Paths.get(System.getProperty("user.dir"), storagePath).toAbsolutePath();
            }
            Path filePath = uploadPath.resolve(fileName);
            
            if (Files.exists(filePath)) {
                Files.delete(filePath);
            }
        } catch (IOException e) {
            System.err.println("删除文件失败: " + fileUrl + ", 错误: " + e.getMessage());
        }
    }

    /**
     * 批量删除文件
     * @param fileUrls 文件 URL 列表
     */
    public void deleteFilesInBatch(java.util.List<String> fileUrls) {
        if (fileUrls != null) {
            fileUrls.forEach(this::deleteFile);
        }
    }

    /**
     * 获取文件存储路径
     */
    public String getStoragePath() {
        return storagePath;
    }

    /**
     * 获取 URL 前缀
     */
    public String getUrlPrefix() {
        return urlPrefix;
    }
}

