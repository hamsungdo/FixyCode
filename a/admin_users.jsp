<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer) session.getAttribute("user_id");
    Integer roleId   = (Integer) session.getAttribute("role_id");
    String  userName = (String) session.getAttribute("user_name");

    if (userId == null || roleId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }
    if (roleId != 1) {
        response.sendRedirect("../u/index.jsp");
        return;
    }

    String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
    String dbUser = "root";
    String dbPass = "root";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql =
            "SELECT u.user_id, u.login_id, u.name, r.role_name " +
            "FROM users u " +
            "JOIN roles r ON u.role_id = r.role_id " +
            "ORDER BY u.user_id ASC";

        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>유저 관리</title>
    <style>
        body {
            margin: 0;
            font-family: "Noto Sans KR", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
            background-color: #FAFAE2;
        }
        .admin-container {
            max-width: 960px;
            margin: 30px auto 40px auto;
            padding: 0 20px;
            box-sizing: border-box;
        }
        .page-header {
            margin-bottom: 14px;
        }
        .page-title {
            font-size: 20px;
            font-weight: 700;
            margin-bottom: 4px;
        }
        .page-sub {
            font-size: 13px;
            color: #555;
        }
        .link-text {
            font-size: 12px;
            color: #555;
            text-decoration: none;
        }
        .link-text:hover { text-decoration: underline; }

        table {
            width: 100%;
            border-collapse: collapse;
            background-color: #FFFFFF;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            font-size: 13px;
        }

        th, td {
            padding: 8px 10px;
            border-bottom: 1px solid #eee;
            text-align: left;
        }
        th {
            background-color: #F5F5F5;
            font-weight: 600;
        }
        tr:last-child td {
            border-bottom: none;
        }

        .role-badge {
            display: inline-block;
            padding: 2px 8px;
            border-radius: 999px;
            font-size: 11px;
            background-color: #FAFAE2;
        }
    </style>
</head>
<body>
<div class="admin-container">

    <div class="page-header">
        <div class="page-title">유저 관리</div>
        <div class="page-sub">
            가입된 사용자 목록과 역할을 확인할 수 있습니다.<br>
            (추후 필요 시 권한 변경, 차단 기능을 확장할 수 있습니다.)<br>
            <a href="admin_index.jsp" class="link-text">← 관리자 대시보드로 돌아가기</a>
        </div>
    </div>

    <table>
        <tr>
            <th>ID</th>
            <th>로그인 ID</th>
            <th>이름</th>
            <th>역할</th>
        </tr>
        <%
            while (rs.next()) {
                int    uid      = rs.getInt("user_id");
                String login_id = rs.getString("login_id");
                String name     = rs.getString("name");
                String roleName = rs.getString("role_name");
                if (login_id == null) login_id = "";
                if (name == null) name = "";
        %>
        <tr>
            <td><%= uid %></td>
            <td><%= login_id %></td>
            <td><%= name %></td>
            <td><span class="role-badge"><%= roleName %></span></td>
        </tr>
        <%
            }
        %>
    </table>

</div>
</body>
</html>
<%
    } catch (Exception e) {
        e.printStackTrace();
%>
<script>
    alert('유저 관리 페이지 로딩 중 오류가 발생했습니다.');
    history.back();
</script>
<%
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
