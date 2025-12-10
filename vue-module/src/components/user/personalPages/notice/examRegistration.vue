<template>
  <div>
    <el-table
      :data="
        fileList.slice((currentPage - 1) * pagesize, currentPage * pagesize)
      "
      style="width: 100%"
      :default-sort="{ prop: 'date', order: 'descending' }"
      v-loading="loading"
    >
      <el-table-column
        prop="examDescription"
        label="考试名称"
        align="center"
        width="200"
      ></el-table-column>
      <el-table-column
        prop="examLocation"
        label="考试地点"
        align="center"
        width="200"
      ></el-table-column>
      <el-table-column
        prop="examStartTime"
        label="考试开始时间"
        align="center"
        width="150"
      ></el-table-column>
      <el-table-column
        prop="examEndTime"
        label="考试结束时间"
        align="center"
        width="150"
      ></el-table-column>
      <el-table-column
        prop="examAnnounce"
        label="成绩公布日期"
        align="center"
        width="250"
      ></el-table-column>
      <el-table-column
        prop="location"
        label="座位"
        align="center"
        width="100"
      ></el-table-column>
      <el-table-column
        prop="examLocationId"
        label="准考证"
        align="center"
      ></el-table-column>
    </el-table>
    <el-pagination
      @current-change="handleCurrentChange"
      :current-page="currentPage"
      :page-size="pagesize"
      background
      align="center"
      layout="total, prev, pager, next, jumper"
      :total="pageTotal"
    >
    </el-pagination>
  </div>
</template>

<script>
import axios from "axios";
import { mapState, mapActions } from "vuex";
export default {
  inject: ["reload"],
  name: "examRegistration",
  data() {
    return {
      loading: false,
      //归档表
      fileList: [],
      //考试信息表
      examList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数组总数
      pageTotal: 0,
      //归档总表
      allFileList: [],
      //用户报名归档表
      userFileList: [],
    };
  },
  computed: {
    ...mapState({
      print: (state) => state.print.all,
      userId: (state) => state.userId.all,
    }),
  },
  data() {
    return {
      loading: false,
      //归档表
      fileList: [],
      //考试信息表
      examList: [],
      //初始页
      currentPage: 1,
      //每页的数据
      pagesize: 10,
      //数组总数
      pageTotal: 0,
      //归档总表
      allFileList: [],
      //用户报名归档表
      userFileList: [],
      //是否是老师/管理者
      isTeacher: false,
    };
  },
  mounted: function () {
    this.checkUserRole();
    var that = this;
    setTimeout(function () {
      if (that.isTeacher) {
        // 如果是老师，显示所有已发布报名的考试
        that.getAllPublishedExams();
      } else {
        // 如果是学生，显示自己报名的考试
        that.getRegistrationList();
        setTimeout(function () {
          that.getLocation();
        }, 300);
      }
    }, 300);
  },
  methods: {
    checkUserRole: function() {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        params: { username: this.print.username },
        url: "/api/users/check",
      }).then(function (response) {
        that.isTeacher = response.data.data;
      });
    },
    
    getAllPublishedExams: function() {
      var that = this;
      this.loading = true;
      // 获取所有已发布报名的考试
      axios.all([
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examEntry/record?pageNum=0&pageSize=1000000",
        }),
        axios({
          headers: { Authorization: this.print.Authorization },
          method: "get",
          url: "/api/examDetail?pageNum=0&pageSize=1000000",
        }),
      ]).then(
        axios.spread(function (entryRecordResponse, examResponse) {
          var examEntryRecords = entryRecordResponse.data.data || [];
          var allExams = examResponse.data.data || [];
          
          // 获取已发布报名的考试
          var examDetailIds = examEntryRecords.map(function(record) {
            return record.examDetailId;
          });
          
          that.fileList = allExams.filter(function(exam) {
            return examDetailIds.indexOf(exam.examDetailId) !== -1;
          });
          
          that.pageTotal = that.fileList.length;
          that.loading = false;
        })
      );
    },
    
    //获取还在报名的考试信息
    getRegistrationList: function () {
      var that = this;
      this.loading = true;
      axios
        .all([
          //报名表
          axios({
            headers: { Authorization: this.print.Authorization },
            method: "get",
            url: "/api/userExamEntry/user?userId=" + this.userId.userId,
          }),
          //考试信息表
          axios({
            headers: { Authorization: this.print.Authorization },
            method: "get",
            url: "/api/examDetail?pageNum=0&pageSize=1000000",
          }),
        ])
        .then(
          axios.spread(function (fileResponse, examResponse) {
            that.fileList = fileResponse.data.data;
            that.examList = examResponse.data.data;
            that.pageTotal = fileResponse.data.data.length;
            var _that = that;
            that.fileList.forEach((item) => {
              // 先尝试从已获取的考试列表中匹配
              var found = false;
              for (var j = 0; j < _that.examList.length; j++) {
                if (item.examDetailId == _that.examList[j].examDetailId) {
                  _that.$set(
                    item,
                    "examDescription",
                    _that.examList[j].examDescription
                  );
                  _that.$set(
                    item,
                    "examStartTime",
                    _that.examList[j].examStartTime
                  );
                  _that.$set(
                    item,
                    "examEndTime",
                    _that.examList[j].examEndTime
                  );
                  _that.$set(
                    item,
                    "examLocation",
                    _that.examList[j].examLocation
                  );
                  _that.$set(
                    item,
                    "examAnnounce",
                    _that.examList[j].examAnnounce
                  );
                  found = true;
                  break;
                }
              }
              
              // 如果匹配不到，尝试通过 examEntryId 获取 examDetailId，然后查询考试信息
              if (!found && item.examEntryId) {
                axios({
                  headers: { Authorization: that.print.Authorization },
                  method: "get",
                  url: "/api/examEntry?examEntryId=" + item.examEntryId,
                }).then(function (reponse) {
                  if (reponse.data && reponse.data.data) {
                    var examDetailId = reponse.data.data.examDetailId;
                    // 再次尝试从列表中匹配
                    for (var i = 0; i < _that.examList.length; i++) {
                      if (examDetailId == _that.examList[i].examDetailId) {
                        _that.$set(
                          item,
                          "examDescription",
                          _that.examList[i].examDescription
                        );
                        _that.$set(
                          item,
                          "examStartTime",
                          _that.examList[i].examStartTime
                        );
                        _that.$set(
                          item,
                          "examEndTime",
                          _that.examList[i].examEndTime
                        );
                        _that.$set(
                          item,
                          "examLocation",
                          _that.examList[i].examLocation
                        );
                        _that.$set(
                          item,
                          "examAnnounce",
                          _that.examList[i].examAnnounce
                        );
                        return;
                      }
                    }
                    // 如果还是匹配不到，单独查询考试信息
                    if (examDetailId) {
                      axios({
                        headers: { Authorization: that.print.Authorization },
                        method: "get",
                        url: "/api/examDetail?examDetailId=" + examDetailId + "&pageNum=0&pageSize=1",
                      }).then(function (examDetailResponse) {
                        if (examDetailResponse.data && examDetailResponse.data.data && examDetailResponse.data.data.length > 0) {
                          var examDetail = examDetailResponse.data.data[0];
                          _that.$set(item, "examDescription", examDetail.examDescription);
                          _that.$set(item, "examStartTime", examDetail.examStartTime);
                          _that.$set(item, "examEndTime", examDetail.examEndTime);
                          _that.$set(item, "examLocation", examDetail.examLocation);
                          _that.$set(item, "examAnnounce", examDetail.examAnnounce);
                        }
                      });
                    }
                  }
                });
              } else if (!found && item.examDetailId) {
                // 如果已经有 examDetailId，直接查询
                axios({
                  headers: { Authorization: that.print.Authorization },
                  method: "get",
                  url: "/api/examDetail?examDetailId=" + item.examDetailId + "&pageNum=0&pageSize=1",
                }).then(function (examDetailResponse) {
                  if (examDetailResponse.data && examDetailResponse.data.data && examDetailResponse.data.data.length > 0) {
                    var examDetail = examDetailResponse.data.data[0];
                    _that.$set(item, "examDescription", examDetail.examDescription);
                    _that.$set(item, "examStartTime", examDetail.examStartTime);
                    _that.$set(item, "examEndTime", examDetail.examEndTime);
                    _that.$set(item, "examLocation", examDetail.examLocation);
                    _that.$set(item, "examAnnounce", examDetail.examAnnounce);
                  }
                });
              }
            });
            that.loading = false;
          })
        );
    },

    handleCurrentChange: function (currentPage) {
      this.currentPage = currentPage;
    },

    getLocation: function () {
      var that = this;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/examLocation/user?userId=" + this.userId.userId,
      }).then(
        function (response) {
          response.data.data.forEach((item) => {
            for (var i = 0; i < that.fileList.length; i++) {
              if (item.userExamEntryId == that.fileList[i].userExamEntryId) {
                that.$set(that.fileList[i], "location", item.location);
                that.$set(
                  that.fileList[i],
                  "examLocationId",
                  item.examLocationId
                );
              }
            }
          });
          that.loading = false;
        },
        function (errpr) {
          that.fileList.forEach((item) => {
            that.$set(item, "location", "未安排座位");
          });
        }
      );
    },
  },
};
</script>