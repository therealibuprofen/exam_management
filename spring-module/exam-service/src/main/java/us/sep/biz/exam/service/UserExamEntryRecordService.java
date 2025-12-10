package us.sep.biz.exam.service;

import us.sep.exam.builder.UserExamEntryRecordBO;

import java.util.List;

public interface UserExamEntryRecordService {


    List<UserExamEntryRecordBO> getUserExamEntryRecordByExamEntry(String examEntryId);

    List<UserExamEntryRecordBO> getUserExamEntryRecordByUserId(String userId);

    List<UserExamEntryRecordBO> getUserExamEntryRecordByIfAttend(boolean ifAttend);

    /**
     * 根据examDetailId获取已报名学生列表
     * @param examDetailId 考试详情ID
     * @return 已报名学生列表
     */
    List<UserExamEntryRecordBO> getUserExamEntryRecordByExamDetailId(String examDetailId);


}
