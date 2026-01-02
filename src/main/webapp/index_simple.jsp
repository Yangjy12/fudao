<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>用户管理系统</title>
    <script src="https://cdn.jsdelivr.net/npm/jquery@3.6.0/dist/jquery.min.js"></script>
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
    </style>
</head>
<body>
    <div class="container">
        <h1>用户管理系统</h1>
        <table border="1">
            <thead>
                <tr>
                    <th>编号</th>
                    <th>姓名</th>
                    <th>年龄</th>
                    <th>性别</th>
                    <th>操作</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach items="${requestScope.users}" var="u">
                    <tr>
                        <td>${u.id }</td>
                        <td>${u.name }</td>
                        <td>${u.age }</td>
                        <td>${u.sex}</td>
                        <td>
                            <a href="${pageContext.request.contextPath}/delAction/${u.id }" onclick="return confirm('确定要删除吗？')">删除</a>
                            <a href="${pageContext.request.contextPath}/edit/${u.id }">修改</a>
                            <a href="${pageContext.request.contextPath}/userDetail/${u.id }">详情</a>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</body>
</html>