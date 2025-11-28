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
            "SELECT r.recipe_id, r.title, r.author_id, u.name AS author_name " +
            "FROM recipes r " +
            "LEFT JOIN users u ON r.author_id = u.user_id " +
            "ORDER BY r.recipe_id DESC";

        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>레시피 관리</title>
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

        .recipe-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-top: 14px;
        }

        .recipe-card {
            background-color: #FFFFFF;
            border-radius: 12px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            padding: 12px 14px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }

        .recipe-main {
            display: flex;
            flex-direction: column;
            gap: 4px;
            min-width: 0;
        }

        .recipe-title {
            font-size: 14px;
            font-weight: 600;
        }

        .recipe-meta {
            font-size: 12px;
            color: #555;
        }

        .recipe-actions {
            display: flex;
            flex-direction: column;
            gap: 6px;
            margin-left: 16px;
            flex-shrink: 0;
        }

        .btn-danger {
            padding: 5px 10px;
            border-radius: 16px;
            border: none;
            background: #FFCDD2;
            font-size: 11px;
            cursor: pointer;
        }
        .btn-danger:hover {
            background: #EF9A9A;
        }

        .recipe-actions form { margin: 0; }

    </style>
</head>
<body>
<div class="admin-container">

    <div class="page-header">
        <div class="page-title">레시피 관리</div>
        <div class="page-sub">
            전체 레시피를 조회하고 필요 시 삭제할 수 있습니다.<br>
            <a href="admin_index.jsp" class="link-text">← 관리자 대시보드로 돌아가기</a>
        </div>
    </div>

    <div class="recipe-list">
        <%
            while (rs.next()) {
                int    rid   = rs.getInt("recipe_id");
                String title = rs.getString("title");
                int    aid   = rs.getInt("author_id");
                String aname = rs.getString("author_name");
                if (title == null) title = "";
                if (aname == null) aname = "알 수 없음";
        %>
        <div class="recipe-card">
            <div class="recipe-main">
                <div class="recipe-title">[#<%= rid %>] <%= title %></div>
                <div class="recipe-meta">
                    작성자: <%= aname %> (ID: <%= (aid == 0 ? "-" : aid) %>)
                </div>
            </div>
            <div class="recipe-actions">
                <!-- 삭제: admin_recipe_delete.jsp (나중에 구현) -->
                <form method="post" action="admin_recipe_delete.jsp"
                      onsubmit="return confirm('이 레시피를 정말 삭제할까요?');">
                    <input type="hidden" name="recipe_id" value="<%= rid %>">
                    <button type="submit" class="btn-danger">레시피 삭제</button>
                </form>
            </div>
        </div>
        <%
            } // while
        %>
    </div>

</div>
</body>
</html>
<%
    } catch (Exception e) {
        e.printStackTrace();
%>
<script>
    alert('레시피 관리 페이지 로딩 중 오류가 발생했습니다.');
    history.back();
</script>
<%
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
