<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <title>用户管理系统</title>
    <script src="https://cdn.jsdelivr.net/npm/jquery@3.6.0/dist/jquery.min.js"></script>
    <style>
        .user-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            object-fit: cover;
        }
    </style>
    <style>
        .container {
            width: 80%;
            margin: 0 auto;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        th, td {
            padding: 10px;
            border: 1px solid #ccc;
            text-align: center;
        }
        th {
            background-color: #f0f0f0;
        }
        .pagination {
            margin-top: 20px;
            text-align: center;
        }
        .pagination a {
            margin: 0 5px;
            padding: 5px 10px;
            border: 1px solid #ccc;
            text-decoration: none;
            color: #333;
        }
        .pagination a.active {
            background-color: #007bff;
            color: white;
            border-color: #007bff;
        }
        .pagination a.disabled {
            background-color: #f5f5f5;
            color: #ccc;
            border-color: #ddd;
            cursor: not-allowed;
            text-decoration: none;
        }
        .search-form {
            margin-bottom: 20px;
        }
        .search-form input {
            margin-right: 10px;
            padding: 5px;
        }
        .batch-operations {
            margin-bottom: 10px;
        }
        .message {
            color: green;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>用户管理系统</h1>
			
			<!-- 路径参数测试链接 -->
			<div style="margin-bottom: 20px; padding: 10px; border: 1px solid #ddd; background-color: #f5f5f5;">
				<h3>路径参数测试</h3>
				<p>示例1：路径传递多个参数 - 查找姓名包含"张"且年龄为25的用户</p>
				<a href="${pageContext.request.contextPath}/user/search/张/25">点击测试：/user/search/张/25</a>
				<p>示例2：路径参数与查询参数混合使用 - 查找姓名包含"李"的用户</p>
				<a href="${pageContext.request.contextPath}/user/search/李">点击测试：/user/search/李</a>
				<p>示例3：混合使用带年龄和分页参数 - 查找姓名包含"王"且年龄为30的用户，第1页，每页5条</p>
				<a href="${pageContext.request.contextPath}/user/search/王?age=30&page=1&size=5">点击测试：/user/search/王?age=30&page=1&size=5</a>
			</div>
        
        <!-- 消息提示 -->
        <c:if test="${not empty message}">
            <div class="message">${message}</div>
        </c:if>
        
        <!-- 搜索表单 -->
        <div class="search-form">
            <form action="${pageContext.request.contextPath}/list" method="get">
                姓名: <input type="text" name="name" value="${name}">
                年龄: <input type="number" name="age" value="${age}">
                <input type="hidden" name="size" value="${pageInfo.pageSize}">
                <input type="submit" value="搜索">
                <a href="${pageContext.request.contextPath}/list?size=${pageInfo.pageSize}">重置</a>
            </form>
        </div>
        
        <!-- 批量操作 -->
        <div class="batch-operations">
            <button onclick="batchDelete()">批量删除</button>
            <button onclick="batchUpdate()">批量修改性别</button>
            <a href="${pageContext.request.contextPath}/batchInsert">批量插入测试数据</a>
        </div>
        
        <!-- 用户列表 -->
        <table border="1">
            <thead>
                <tr>
                    <th><input type="checkbox" id="selectAll"></th>
                    <th>编号</th>
                    <th>头像</th>
                    <th>姓名</th>
                    <th>年龄</th>
                    <th>性别</th>
                    <th>生日</th>
                    <th>操作</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach items="${requestScope.users}" var="u">
                    <tr>
                        <td><input type="checkbox" name="ids" value="${u.id}"></td>
                        <td>${u.id }</td>
                        <td>
    <c:choose>
        <c:when test="${not empty u.imagePath}">
            <c:choose>
                <c:when test="${fn:startsWith(u.imagePath, 'http://') or fn:startsWith(u.imagePath, 'https://')}">
                    <img src="${u.imagePath}" alt="${u.name}的头像" class="user-avatar">
                </c:when>
                <c:otherwise>
                    <img src="${pageContext.request.contextPath}${u.imagePath}" alt="${u.name}的头像" class="user-avatar">
                </c:otherwise>
            </c:choose>
        </c:when>
        <c:otherwise>
            <span>暂无头像</span>
        </c:otherwise>
    </c:choose>
</td>
                        <td>${u.name }</td>
                        <td>${u.age }</td>
                        <td>${u.sex}</td>
                        <!-- 日期格式化显示 -->
                        <td>
                            <fmt:formatDate value="${u.birthDate}" pattern="yyyy-MM-dd" />
                        </td>
                        <td>
                            <a href="${pageContext.request.contextPath}/delAction/${u.id }" onclick="return confirm('确定要删除吗？')">删除</a>
                            <a href="${pageContext.request.contextPath}/edit/${u.id }?size=${pageInfo.pageSize}">修改</a>
                            <a href="${pageContext.request.contextPath}/userDetail/${u.id }?size=${pageInfo.pageSize}">详情</a>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
        
        <!-- 分页导航 -->
        <div class="pagination">
            <!-- 总是显示首页和上一页按钮，不管是否有上一页 -->
            <a href="${pageContext.request.contextPath}/list?page=1&size=${pageInfo.pageSize}&name=${name}&age=${age}" 
               class="${pageInfo.pageNum == 1 ? 'disabled' : ''}">首页</a>
            <a href="${pageContext.request.contextPath}/list?page=${pageInfo.pageNum-1}&size=${pageInfo.pageSize}&name=${name}&age=${age}" 
               class="${pageInfo.pageNum == 1 ? 'disabled' : ''}">上一页</a>
            
            <!-- 显示页码 -->
            <c:forEach begin="1" end="${pageInfo.pages}" var="i">
                <a href="${pageContext.request.contextPath}/list?page=${i}&size=${pageInfo.pageSize}&name=${name}&age=${age}" 
                   class="${i == pageInfo.pageNum ? 'active' : ''}">${i}</a>
            </c:forEach>
            
            <!-- 总是显示下一页和末页按钮，不管是否有下一页 -->
            <a href="${pageContext.request.contextPath}/list?page=${pageInfo.pageNum+1}&size=${pageInfo.pageSize}&name=${name}&age=${age}" 
               class="${pageInfo.pageNum == pageInfo.pages ? 'disabled' : ''}">下一页</a>
            <a href="${pageContext.request.contextPath}/list?page=${pageInfo.pages}&size=${pageInfo.pageSize}&name=${name}&age=${age}" 
               class="${pageInfo.pageNum == pageInfo.pages ? 'disabled' : ''}">末页</a>
            
            <!-- 显示分页信息 -->
            <span>共 ${pageInfo.total} 条记录，第 ${pageInfo.pageNum} / ${pageInfo.pages} 页</span>
        </div>
    </div>
    
    <script>
        // 全选/取消全选
        $('#selectAll').click(function() {
            $('input[name="ids"]').prop('checked', $(this).prop('checked'));
        });
        
        // 批量删除
        function batchDelete() {
            var ids = [];
            $('input[name="ids"]:checked').each(function() {
                ids.push($(this).val());
            });
            
            if (ids.length == 0) {
                alert('请选择要删除的用户');
                return;
            }
            
            if (confirm('确定要删除选中的用户吗？')) {
                window.location.href = '${pageContext.request.contextPath}/batchDelete?ids=' + ids.join(',') + '&size=${pageInfo.pageSize}';
            }
        }
        
        // 批量修改性别
        function batchUpdate() {
            var ids = [];
            $('input[name="ids"]:checked').each(function() {
                ids.push($(this).val());
            });
            
            if (ids.length == 0) {
                alert('请选择要修改的用户');
                return;
            }
            
            if (confirm('确定要批量修改选中用户的性别吗？')) {
                window.location.href = '${pageContext.request.contextPath}/batchUpdate?ids=' + ids.join(',') + '&size=${pageInfo.pageSize}';
            }
        }
    </script>
</body>
</html>