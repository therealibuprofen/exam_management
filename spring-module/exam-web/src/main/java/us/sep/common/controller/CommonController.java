package us.sep.common.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import us.sep.common.annotion.AvoidRepeatableCommit;
import us.sep.common.annotion.LoggerName;
import us.sep.common.service.LocalFileStorageService;
import us.sep.util.common.Result;
import us.sep.util.enums.CommonResultCode;
import us.sep.util.log.Log;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import java.io.IOException;

@CrossOrigin
@RestController
@RequestMapping(value = "/common")
public class CommonController {

    @Resource
    private LocalFileStorageService localFileStorageService;


    /**
     * 上传文件到本地存储
     * @param multipartFile
     * @return
     * @throws IOException
     */

    @AvoidRepeatableCommit
    @PostMapping("/aliyun")
    @PreAuthorize("hasAnyRole('ROLE_USER','ROLE_MANAGER','ROLE_ADMIN')")
    @Log(loggerName = LoggerName.WEB_DIGEST)
    public Result<String> uploadImgLocal(@RequestParam("file") MultipartFile multipartFile, @RequestParam("fileName") String fileName , HttpServletRequest request) throws IOException {
                String path = localFileStorageService.uploadFile(multipartFile, fileName + ".png");
                return new Result<>(true,CommonResultCode.SUCCESS.getCode(),CommonResultCode.SUCCESS.getMessage(), path);
    }

    /**
     * 删除本地文件
     * @param fileUrl
     * @return
     * @throws IOException
     */
    @PreAuthorize("hasAnyRole('ROLE_USER','ROLE_MANAGER','ROLE_ADMIN')")
    @Log(loggerName = LoggerName.WEB_DIGEST)
    @DeleteMapping("/aliyun")
    public Result<String> deleteImgLocal(@RequestParam("fileurl") String fileUrl , HttpServletRequest request) throws IOException {
       localFileStorageService.deleteFile(fileUrl);
        return new Result<>(true,CommonResultCode.SUCCESS.getCode(),CommonResultCode.SUCCESS.getMessage(), "删除成功");
    }


}
