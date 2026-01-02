<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<html>
<head>
    <title>修改用户信息</title>
    <style>
        .container {
            width: 50%;
            margin: 0 auto;
            padding: 20px;
            border: 1px solid #ccc;
            border-radius: 5px;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: inline-block;
            width: 100px;
        }
        .form-group input {
            padding: 5px;
            width: 200px;
        }
        .error {
            color: red;
            font-size: 12px;
            margin-left: 105px;
        }
        #imagePreview img {
            max-width: 200px;
            max-height: 200px;
        }
    </style>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <div class="container">
        <h3>修改用户信息</h3>
        <form action="${pageContext.request.contextPath}/updateAction" method="post" enctype="multipart/form-data">
            <input type="hidden" name="id" value="${requestScope.user.id}">
            <input type="hidden" name="imagePath" id="imagePath" value="${requestScope.user.imagePath}">
            
            <div class="form-group">
                姓名: <input type="text" name="name" value="${requestScope.user.name}" required>
            </div>
            
            <div class="form-group">
                年龄: <input type="number" name="age" value="${requestScope.user.age}" min="1" max="150" required>
            </div>
            
            <div class="form-group">
                性别: 
                <select name="sex">
                    <option value="男" ${requestScope.user.sex eq '男' ? 'selected' : ''}>男</option>
                    <option value="女" ${requestScope.user.sex eq '女' ? 'selected' : ''}>女</option>
                </select>
            </div>
            
            <div class="form-group">
                生日: <input type="date" name="birthDate" value="<fmt:formatDate value="${requestScope.user.birthDate}" pattern="yyyy-MM-dd" />">
            </div>
            
            <div class="form-group">
                图片: <input type="file" name="imageFile" id="image" accept="image/*">
                <div class="image-preview" id="imagePreview">
                    <c:if test="${not empty requestScope.user.imagePath}">
                        <c:choose>
                            <c:when test="${fn:startsWith(requestScope.user.imagePath, 'http://') or fn:startsWith(requestScope.user.imagePath, 'https://')}">
                                <img src="${requestScope.user.imagePath}" alt="用户图片">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}${requestScope.user.imagePath}" alt="用户图片">
                            </c:otherwise>
                        </c:choose>
                    </c:if>
                    <c:if test="${empty requestScope.user.imagePath}">
                        <span>暂无图片</span>
                    </c:if>
                </div>
                <button type="button" id="uploadBtn">上传图片</button>
            </div>
            
            <div class="form-group">
                <input type="submit" value="更新">
                <input type="reset" value="重置">
                <a href="${pageContext.request.contextPath}/list?size=${size}">取消</a>
            </div>
        </form>
        
        <script>
        $(document).ready(function() {
            // 初始化预览图片，处理现有图片（包括外部URL和本地路径）
            var currentImagePath = $('#imagePath').val();
            if (currentImagePath) {
                var displayPath;
                if (currentImagePath.startsWith('http://') || currentImagePath.startsWith('https://')) {
                    displayPath = currentImagePath;
                } else {
                    displayPath = '${pageContext.request.contextPath}' + currentImagePath;
                }
                $('#imagePreview').html('<img src="' + displayPath + '" alt="当前头像" style="max-width:200px; max-height:200px;">');
            }

            // 预览选中的图片并自动上传
            $('#image').change(function() {
                var file = this.files[0];
                if (file) {
                    // 预览选中的图片
                    var reader = new FileReader();
                    reader.onload = function(e) {
                        $('#imagePreview').html('<img src="' + e.target.result + '" alt="图片预览" style="max-width:200px; max-height:200px;">');
                        
                        // 自动上传图片
                        var formData = new FormData();
                        formData.append('image', file);
                        $.ajax({
                            url: '${pageContext.request.contextPath}/uploadImage',
                            type: 'POST',
                            data: formData,
                            processData: false,
                            contentType: false,
                            success: function(response) {
                                if(response.startsWith('error:')) {
                                     alert('Image upload failed: ' + response);
                                } else {
                                    alert('图片上传成功');
                                    // 更新隐藏的imagePath字段
                                    $('#imagePath').val(response);
                                    // 更新预览图片为上传后的图片
                                    if (response.startsWith('http://') || response.startsWith('https://')) {
                                        $('#imagePreview').html('<img src="' + response + '" alt="上传的图片" style="max-width:200px; max-height:200px;">');
                                    } else {
                                        $('#imagePreview').html('<img src="${pageContext.request.contextPath}' + response + '" alt="上传的图片" style="max-width:200px; max-height:200px;">');
                                    }
                                }
                            },
                            error: function(xhr, status, error) {
                                alert('图片上传失败: ' + xhr.responseText || error);
                            }
                        });
                    }
                    reader.readAsDataURL(file);
                }
            });

            // 上传图片按钮功能（如果需要）
            $('#uploadBtn').click(function() {
                // 触发文件选择
                $('#image').click();
            });
        });
    </script>
    </div>
</body>
</html>