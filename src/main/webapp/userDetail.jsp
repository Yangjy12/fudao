<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <title>用户详情</title>
    <style>
        .container {
            width: 60%;
            margin: 0 auto;
            padding: 20px;
            border: 1px solid #ccc;
            border-radius: 5px;
        }
        .info-item {
            margin-bottom: 15px;
        }
        .info-label {
            display: inline-block;
            width: 100px;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>用户详情</h1>
        <div class="info-item">
            <span class="info-label">编号：</span>
            <span>${user.id}</span>
        </div>
        <div class="info-item">
            <span class="info-label">头像：</span>
            <span>
                <c:choose>
                    <c:when test="${not empty user.imagePath}">
                        <c:choose>
                            <c:when test="${fn:startsWith(user.imagePath, 'http://') or fn:startsWith(user.imagePath, 'https://')}">
                                <img src="${user.imagePath}" alt="${user.name}的头像" style="width: 100px; height: 100px; border-radius: 50%; object-fit: cover;">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}${user.imagePath}" alt="${user.name}的头像" style="width: 100px; height: 100px; border-radius: 50%; object-fit: cover;">
                            </c:otherwise>
                        </c:choose>
                    </c:when>
                    <c:otherwise>
                        <span>暂无头像</span>
                    </c:otherwise>
                </c:choose>
            </span>
        </div>
        <div class="info-item">
            <span class="info-label">姓名：</span>
            <span>${user.name}</span>
        </div>
        <div class="info-item">
            <span class="info-label">年龄：</span>
            <span>${user.age}</span>
        </div>
        <div class="info-item">
            <span class="info-label">性别：</span>
            <span>${user.sex}</span>
        </div>
        <div class="info-item">
            <span class="info-label">生日：</span>
            <span><fmt:formatDate value="${user.birthDate}" pattern="yyyy-MM-dd" /></span>
        </div>
        <div class="info-item">
            <a href="${pageContext.request.contextPath}/list?size=${size}">返回列表</a>
        </div>
        
        <!-- 级联查询结果示例 -->
        <h2>用户订单信息（级联查询示例）</h2>
        <c:if test="${empty userOrders}">
            <p>该用户暂无订单信息</p>
        </c:if>
        <c:if test="${not empty userOrders}">
            <table border="1">
                <thead>
                    <tr>
                        <th>订单编号</th>
                        <th>订单金额</th>
                        <th>下单时间</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach items="${userOrders}" var="order">
                        <tr>
                            <td>${order.id}</td>
                            <td>${order.amount}</td>
                            <td><fmt:formatDate value="${order.orderDate}" pattern="yyyy-MM-dd HH:mm:ss" /></td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </c:if>
    </div>
</body>
</html>