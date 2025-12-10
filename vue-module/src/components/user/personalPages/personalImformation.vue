<template>
  <div>
    <br />
    <el-container>
      <el-main>
        <el-form :model="personInfo" class="demo-ruleForm" v-if="ifUpdate">
          <div class="form-group">
            <el-form-item prop="realName"
              >姓名
              <el-input
                type="text"
                autocomplete="off"
                v-model="personInfo.realName"
                :disabled="true"
            /></el-form-item>
          </div>
          <div class="form-group">
            <el-form-item prop="stuNo"
              >学号
              <el-input
                type="text"
                autocomplete="off"
                v-model="personInfo.stuNo"
                :disabled="true"
              /></el-form-item>
          </div>
          <div class="form-group">
            <el-form-item prop="major"
              >专业
              <el-input
                type="text"
                autocomplete="off"
                v-model="personInfo.major"
                :disabled="true"
              /></el-form-item>
          </div>
          <div class="form-group">
            <el-form-item prop="className"
              >专业班级
              <el-input
                type="text"
                autocomplete="off"
                v-model="personInfo.className"
                :disabled="true"
              /></el-form-item>
          </div>
          <div class="form-group">
            <el-form-item prop="identificationNumber"
              >身份证号码
              <el-input
                type="text"
                autocomplete="off"
                v-model="personInfo.identificationNumber"
                :disabled="true"
              /></el-form-item>
          </div>
          <el-button @click="changeIfUpdate">更改信息</el-button>
        </el-form>

        <el-form
          :model="personInfoUpdate"
          ref="personInfoUpdate"
          :rules="rule"
          class="demo-ruleForm"
          v-if="!ifUpdate"
        >
          <fieldset>
            <div class="form-group">
              <el-form-item prop="u_realName"
                >姓名
                <el-input
                  type="text"
                  autocomplete="off"
                  v-model="personInfoUpdate.u_realName"
              /></el-form-item>
            </div>
            <div class="form-group">
              <el-form-item prop="u_stuNo"
                >学号
                <el-input
                  type="text"
                  autocomplete="off"
                  v-model="personInfoUpdate.u_stuNo"
              /></el-form-item>
            </div>
            <div class="form-group">
              <el-form-item prop="u_major"
                >专业<br />
                <el-select
                  v-model="personInfoUpdate.u_major"
                  placeholder="请选择"
                  @change="getClassList(personInfoUpdate.u_major)"
                  :loading="majorListLoading"
                >
                  <el-option
                    v-for="item in majorList"
                    :key="item.discipline"
                    :label="item.major + '系' + item.discipline"
                    :value="item.discipline"
                  >
                  </el-option> </el-select
              ></el-form-item>
            </div>
            <div class="form-group" v-if="chooseMajor">
              <el-form-item prop="u_className"
                >专业班级<br />
                <el-select
                  v-model="personInfoUpdate.u_className"
                  placeholder="请选择"
                >
                  <el-option
                    v-for="item in classList"
                    :key="item"
                    :label="item"
                    :value="item"
                  >
                  </el-option> </el-select
              ></el-form-item>
            </div>
            <div class="form-group">
              <el-form-item prop="u_identificationNumber"
                >身份证号码
                <el-input
                  type="text"
                  autocomplete="off"
                  v-model="personInfoUpdate.u_identificationNumber"
              /></el-form-item>
            </div>
          </fieldset>
          <el-button type="button" @click="changeIfUpdate">取消更改</el-button>
          <el-button type="button" @click="dialogVisible = true"
            >更改信息</el-button
          >

          <el-dialog title="提示" :visible.sync="dialogVisible" width="30%">
            <span>确认修改个人信息吗？</span>
            <span slot="footer" class="dialog-footer">
              <el-button @click="dialogVisible = false">取 消</el-button>
              <el-button
                type="primary"
                @click="updateInformation('personInfoUpdate')"
                >确 定</el-button
              >
            </span>
          </el-dialog>
        </el-form>
      </el-main>
      <el-footer></el-footer>
    </el-container>
  </div>
</template>

<script>
import { mapState, mapActions } from "vuex";
import axios from "axios";
export default {
  inject: ["reload"],
  name: "personalImformation",
  data() {
    return {
      personInfo: {
        realName: "",
        stuNo: "",
        major: "",
        className: "",
        identificationNumber: "",
      },
      ifUpdate: true,

      //获得专业列表
      majorList: [],
      //专业列表加载状态
      majorListLoading: false,
      //获得班级列表
      classList: [],
      chooseMajor: false,

      //更新专用，判断是录入还是更新
      personInfoUpdate: {
        u_realName: "",
        u_stuNo: "",
        u_major: "",
        u_className: "",
        u_identificationNumber: "",
      },
      dialogVisible: false,

      rule: {
        u_realName: [
          { required: true, message: "请输入姓名", trigger: "blur" },
        ],
        u_stuNo: [
          { required: true, message: "请输入学号", trigger: "blur" },
          { min: 9, max: 10, message: "请输入正确的学号", trigger: "blur" },
        ],
        u_major: [{ required: true, message: "请输入专业", trigger: "blur" }],
        u_className: [
          { required: true, message: "请输入班级号", trigger: "blur" },
        ],
        u_identificationNumber: [
          { required: true, message: "请输入身份证", trigger: "blur" },
          {
            min: 15,
            max: 18,
            message: "请如实填写18位身份证号码",
            trigger: "blur",
          },
          {
            required: true,
            pattern: /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/,
            message: "身份证格式错误，请输入正确的身份证号码",
            trigger: "blur",
          },
        ],
      },
    };
  },
  mounted: function () {
    this.getImformation();
  },
  computed: {
    ...mapState({
      print: (state) => state.print.all,
      userId: (state) => state.userId.all,
    }),
  },
  methods: {
    getImformation: function () {
      var that = this;
      axios({
        headers: {
          Authorization: this.print.Authorization,
        },
        method: "get",
        url: "/api/userInfo?username=" + this.print.username,
      }).then(
        function (reponse) {
          that.personInfo = reponse.data.data || {
            realName: "",
            stuNo: "",
            major: "",
            className: "",
            identificationNumber: ""
          };

          that.personInfoUpdate.u_realName = that.personInfo.realName || "";
          that.personInfoUpdate.u_stuNo = that.personInfo.stuNo || "";
          that.personInfoUpdate.u_major = that.personInfo.major || "";
          that.personInfoUpdate.u_className = that.personInfo.className || "";
          that.personInfoUpdate.u_identificationNumber = that.personInfo.identificationNumber || "";
          
          // 如果用户信息为空，默认进入编辑模式
          if (!that.personInfo.realName || that.personInfo.realName === "") {
            that.ifUpdate = false;
            // 加载专业列表
            that.loadMajorList();
          }
        },
        function (err) {
          // 如果用户信息不存在，初始化空数据并进入编辑模式
          that.personInfo = {
            realName: "",
            stuNo: "",
            major: "",
            className: "",
            identificationNumber: ""
          };
          that.personInfoUpdate.u_realName = "";
          that.personInfoUpdate.u_stuNo = "";
          that.personInfoUpdate.u_major = "";
          that.personInfoUpdate.u_className = "";
          that.personInfoUpdate.u_identificationNumber = "";
          // 默认进入编辑模式
          that.ifUpdate = false;
          // 加载专业列表
          that.loadMajorList();
        }
      );

      // 已取消头像功能，不再获取头像
    },

    changeIfUpdate: function () {
      this.ifUpdate = !this.ifUpdate;
      // 同步数据到编辑表单
      this.personInfoUpdate.u_realName = this.personInfo.realName || "";
      this.personInfoUpdate.u_stuNo = this.personInfo.stuNo || "";
      this.personInfoUpdate.u_major = this.personInfo.major || "";
      this.personInfoUpdate.u_className = this.personInfo.className || "";
      this.personInfoUpdate.u_identificationNumber = this.personInfo.identificationNumber || "";
      
      if (this.personInfoUpdate.u_major != "") {
        this.chooseMajor = true;
        // 如果已有专业，加载对应的班级列表
        this.getClassList(this.personInfoUpdate.u_major);
      } else {
        this.chooseMajor = false;
      }

      // 如果进入编辑模式，加载专业列表
      if (!this.ifUpdate) {
        this.loadMajorList();
      }
    },
    
    loadMajorList: function () {
      //获得专业列表
      var that = this;
      that.majorListLoading = true;
      axios({
        headers: { Authorization: this.print.Authorization },
        method: "get",
        url: "/api/major/all?pageNum=0&pageSize=100000",
      }).then(function (response) {
        console.log("专业列表API响应:", response.data);
        if (response.data && response.data.data && response.data.data.length > 0) {
          that.majorList = [];
          // 使用 forEach 方法创建新数组，避免索引问题
          response.data.data.forEach(function(item) {
            that.majorList.push({
              major: item.major,
              discipline: item.discipline,
            });
          });
          // 去重：只保留唯一的 discipline
          that.majorList = that.unique(that.majorList);
          console.log("处理后的专业列表:", that.majorList);
          console.log("专业列表数量:", that.majorList.length);
        } else {
          console.warn("专业列表数据为空");
          that.majorList = [];
          that.$message.warning("专业列表数据为空，请联系管理员添加专业数据");
        }
        that.majorListLoading = false;
      }).catch(function (error) {
        console.error("加载专业列表失败:", error);
        var errorMsg = "未知错误";
        if (error.response && error.response.data && error.response.data.message) {
          errorMsg = error.response.data.message;
        } else if (error.message) {
          errorMsg = error.message;
        }
        that.$message.error("加载专业列表失败: " + errorMsg);
        that.majorList = [];
        that.majorListLoading = false;
      });
    },

    //去掉相同项
    unique(arr) {
      const res = new Map();
      return arr.filter(
        (arr) => !res.has(arr.discipline) && res.set(arr.discipline, 1)
      );
    },

    getClassList: function (major) {
      this.personInfoUpdate.u_className = "";
      if (major != "") {
        this.classList = [];
        this.chooseMajor = true;
        var that = this;
        
        // 如果专业列表为空，先加载专业列表
        if (!this.majorList || this.majorList.length === 0) {
          console.log("专业列表为空，先加载专业列表");
          this.loadMajorList();
          // 等待专业列表加载完成后再查找
          setTimeout(function() {
            that.getClassList(major);
          }, 500);
          return;
        }
        
        let value = "";
        console.log("当前专业列表:", this.majorList);
        console.log("查找的discipline:", major);
        console.log("专业列表长度:", this.majorList.length);
        
        // 查找对应的 major（专业大类）
        for (var i = 0; i < this.majorList.length; i++) {
          console.log("比较:", this.majorList[i].discipline, "===", major, "?", this.majorList[i].discipline === major);
          if (this.majorList[i].discipline == major) {
            value = this.majorList[i].major;
            console.log("找到匹配项，major:", value);
            break; // 找到后立即退出
          }
        }
        
        console.log("选择的专业discipline:", major);
        console.log("对应的专业major:", value);
        if (value) {
          axios({
            headers: { Authorization: this.print.Authorization },
            method: "get",
            url: "/api/major?major=" + encodeURIComponent(value),
          }).then(function (reponse) {
            console.log("获取班级列表响应:", reponse.data);
            if (reponse.data && reponse.data.data) {
              var classSet = new Set(); // 使用Set去重
              reponse.data.data.forEach((item) => {
                console.log("班级项:", item);
                if (item.discipline == major && item.className) {
                  classSet.add(item.className);
                }
              });
              that.classList = Array.from(classSet).sort(); // 转换为数组并排序
              console.log("最终班级列表:", that.classList);
              if (that.classList.length === 0) {
                that.$message.warning("该专业暂无班级数据");
              }
            } else {
              console.warn("返回数据为空");
              that.$message.warning("该专业暂无班级数据");
            }
          }).catch(function (error) {
            console.error("获取班级列表失败:", error);
            var errorMsg = "未知错误";
            if (error.response && error.response.data && error.response.data.message) {
              errorMsg = error.response.data.message;
            } else if (error.message) {
              errorMsg = error.message;
            }
            that.$message.error("获取班级列表失败: " + errorMsg);
          });
        } else {
          console.warn("未找到对应的专业major");
          that.$message.warning("未找到对应的专业信息");
        }
      } else {
        this.chooseMajor = false;
        this.classList = [];
      }
    },

    updateInformation: function (formName) {
      this.$refs[formName].validate((valid) => {
        if (valid) {
          var that = this;
          //判断是录入还是更新
          //只要有一个空值就是录入
          if (this.personInfo.realName == "") {
            console.log("录入 post");
            //录入 post请求
            // 使用URLSearchParams构建表单数据
            var formData = new URLSearchParams();
            formData.append("username", this.print.username);
            formData.append("realName", this.personInfoUpdate.u_realName);
            formData.append("className", this.personInfoUpdate.u_className);
            formData.append("stuNo", this.personInfoUpdate.u_stuNo);
            formData.append("major", this.personInfoUpdate.u_major);
            formData.append("identificationNumber", this.personInfoUpdate.u_identificationNumber);
            
            axios({
              method: "post",
              url: "/api/userInfo",
              data: formData,
              headers: {
                Authorization: this.print.Authorization,
                "Content-Type":
                  "application/x-www-form-urlencoded; charset=UTF-8",
              },
            }).then(
              function (reponse) {
                that.$message({
                  message: "更改成功",
                  type: "success",
                });
                // 更新本地数据，不刷新页面
                that.personInfo = reponse.data.data;
                that.ifUpdate = true;
                that.dialogVisible = false;
              },
              function (err) {
                that.$message.error("更改失败");
                that.dialogVisible = false;
              }
            );
          } else {
            console.log("更新 put");
            //更新 put请求
            // 使用URLSearchParams构建表单数据
            var formData = new URLSearchParams();
            formData.append("username", this.print.username);
            formData.append("realName", this.personInfoUpdate.u_realName);
            formData.append("className", this.personInfoUpdate.u_className);
            formData.append("stuNo", this.personInfoUpdate.u_stuNo);
            formData.append("major", this.personInfoUpdate.u_major);
            formData.append("identificationNumber", this.personInfoUpdate.u_identificationNumber);
            
            axios({
              method: "put",
              url: "/api/userInfo",
              data: formData,
              headers: {
                Authorization: this.print.Authorization,
                "Content-Type":
                  "application/x-www-form-urlencoded; charset=UTF-8",
              },
            }).then(
              function (reponse) {
                that.$message({
                  message: "更改成功",
                  type: "success",
                });
                // 更新本地数据，不刷新页面
                that.personInfo = reponse.data.data;
                that.ifUpdate = true;
                that.dialogVisible = false;
              },
              function (err) {
                that.$message.error("更改失败");
                that.dialogVisible = false;
              }
            );
          }
        } else {
          this.dialogVisible = false;
          return false;
        }
      });
    },

  },
};
</script>