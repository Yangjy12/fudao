# 用户管理系统 - 图片预览功能说明

## 项目概述

这是一个基于Spring MVC + MyBatis的用户管理系统，我们在此基础上新增了图片预览功能。

## 图片预览功能实现

### 1. 数据库存储方式

我们通过在User实体中添加`imagePath`字段来存储图片路径，图片文件实际存储在项目的`webapp/images/`目录下，数据库中仅保存相对路径信息（如：`/images/avatar_123456.jpg`）。

### 2. 实现的功能

1. **图片上传功能**：
   - 在编辑用户页面添加了图片上传控件
   - 使用AJAX实现异步上传，提升用户体验
   - 支持预览所选图片
   - 自动生成唯一文件名，避免文件覆盖

2. **图片预览功能**：
   - 在用户列表页面显示用户头像
   - 在用户详情页面显示用户头像
   - 统一使用`<img src="${pageContext.request.contextPath}${user.imagePath}">`格式指向图片路径
   - 当用户没有头像时显示"暂无头像"提示

3. **技术实现细节**：
   - 使用Spring MVC的`MultipartFile`处理文件上传
   - 配置了文件上传解析器，限制最大上传大小为10MB
   - 添加了必要的依赖（commons-fileupload, commons-io）

## 如何使用

### 上传用户头像

1. 进入用户管理系统首页
2. 点击任意用户的"修改"链接
3. 在编辑页面的"头像"部分，点击"选择图片"按钮
4. 从本地选择一张图片，系统会自动预览
5. 点击"上传头像"按钮完成上传
6. 点击"修改"按钮保存用户信息

### 查看用户头像

- **用户列表页面**：每个用户行的"头像"列会显示用户头像或"暂无头像"提示
- **用户详情页面**：在用户信息部分会显示用户头像或"暂无头像"提示

## 关于"仅学生可显示图片"的建议

目前系统中User实体没有区分用户身份（学生/非学生）的字段。要实现"仅学生可显示图片"的功能，建议进行以下扩展：

1. **在数据库中添加学生身份字段**：
   - 在user表中添加`is_student`字段（bit类型或int类型）

2. **更新User实体类**：
   ```java
   private Boolean isStudent;
   // 添加getter和setter方法
   ```

3. **修改Mapper文件**：
   - 在SQL语句中包含`is_student`字段

4. **更新前端页面**：
   - 在index.jsp和userDetail.jsp中添加条件判断
   ```jsp
   <c:if test="${user.isStudent && not empty user.imagePath}">
       <img src="${pageContext.request.contextPath}${user.imagePath}" alt="${user.name}的头像">
   </c:if>
   ```

## 项目结构

```
demo/
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/example/demo/
│   │   │       ├── controller/
│   │   │       │   └── UserController.java
│   │   │       ├── dao/
│   │   │       │   └── IUserDAO.java
│   │   │       └── entity/
│   │   │           └── User.java
│   │   ├── resources/
│   │   │   └── mapper/
│   │   │       └── UserMapper.xml
│   │   └── webapp/
│   │       ├── images/          # 图片存储目录
│   │       ├── index.jsp        # 用户列表页面
│   │       ├── edit.jsp         # 用户编辑页面
│   │       └── userDetail.jsp   # 用户详情页面
└── pom.xml
```