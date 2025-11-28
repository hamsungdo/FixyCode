<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%
    // 세션 전체 삭제
    session.invalidate();
%>
<script>
    alert('로그아웃 되었습니다.');
    location.href = 'login.jsp';
</script>
