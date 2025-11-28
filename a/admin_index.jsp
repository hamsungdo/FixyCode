<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer) session.getAttribute("user_id");
    Integer roleId   = (Integer) session.getAttribute("role_id");
    String  userName = (String) session.getAttribute("user_name");

    // ★ 로그인 / 관리자 체크
    if (userId == null || roleId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }
    if (roleId != 1) {   // ADMIN만 접근
        response.sendRedirect("../u/index.jsp");
        return;
    }

    String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
    String dbUser = "root";
    String dbPass = "root";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    int productCount = 0;
    int recipeCount  = 0;
    int userCount    = 0;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // 전체 상품 수
        pstmt = conn.prepareStatement("SELECT COUNT(*) FROM products");
        rs = pstmt.executeQuery();
        if (rs.next()) productCount = rs.getInt(1);
        rs.close(); pstmt.close();

        // 전체 레시피 수
        pstmt = conn.prepareStatement("SELECT COUNT(*) FROM recipes");
        rs = pstmt.executeQuery();
        if (rs.next()) recipeCount = rs.getInt(1);
        rs.close(); pstmt.close();

        // 전체 유저 수
        pstmt = conn.prepareStatement("SELECT COUNT(*) FROM users");
        rs = pstmt.executeQuery();
        if (rs.next()) userCount = rs.getInt(1);
        rs.close(); pstmt.close();

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>관리자 대시보드</title>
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

        /* 상단 카드 (인사 / 요약) */
        .admin-header-card {
            background-color: #FFFFFF;
            border-radius: 18px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            padding: 18px 20px;
            margin-bottom: 20px;
        }
        .admin-title {
            font-size: 22px;
            font-weight: 700;
            margin-bottom: 4px;
        }
        .admin-sub {
            font-size: 13px;
            color: #555;
            margin-bottom: 10px;
        }
        .admin-sub strong { font-weight: 700; }
        .admin-summary {
            display: flex;
            gap: 18px;
            flex-wrap: wrap;
            font-size: 13px;
            color: #333;
        }
        .admin-summary-item {
            background: #FAFAE2;
            border-radius: 12px;
            padding: 6px 10px;
        }
        .link-text {
            font-size: 12px;
            color: #555;
            text-decoration: none;
        }
        .link-text:hover {
            text-decoration: underline;
        }

        /* 관리 섹션 (3개 버튼) */
        .admin-sections {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 16px;
            margin-top: 10px;
        }

        .admin-card {
            background-color: #FFFFFF;
            border-radius: 18px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            padding: 16px 16px 14px 16px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            min-height: 140px;
        }

        .admin-card-title {
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 6px;
        }
        .admin-card-desc {
            font-size: 12px;
            color: #555;
            margin-bottom: 10px;
        }

        .admin-card-info {
            font-size: 11px;
            color: #888;
            margin-bottom: 8px;
        }

        .btn-primary {
            display: inline-block;
            padding: 7px 12px;
            font-size: 12px;
            border-radius: 18px;
            border: none;
            background: #D3F36B;
            color: #333;
            text-decoration: none;
            cursor: pointer;
            align-self: flex-end;
        }

        .btn-primary:hover {
            background: #c3e55b;
        }
    </style>
</head>
<body>
<div class="admin-container">

    <!-- 상단 인사 카드 -->
    <div class="admin-header-card">
        <div class="admin-title">관리자 대시보드</div>
        <div class="admin-sub">
            안녕하세요, <strong><%= userName %></strong> 님.<br />
            Fixy 서비스의 레시피 · 상품 · 유저 정보를 한 곳에서 관리할 수 있습니다.
        </div>
        <div class="admin-summary">
            <div class="admin-summary-item">전체 상품 수: <strong><%= productCount %></strong> 개</div>
            <div class="admin-summary-item">전체 레시피 수: <strong><%= recipeCount %></strong> 개</div>
            <div class="admin-summary-item">전체 유저 수: <strong><%= userCount %></strong> 명</div>
        </div>
        <div style="margin-top: 8px;">
            <a href="../u/index.jsp" class="link-text">← 사용자 메인으로 이동</a>
        </div>
    </div>

    <!-- 관리 영역 3칸 -->
    <div class="admin-sections">
        <!-- 레시피 관리 -->
        <div class="admin-card">
            <div>
                <div class="admin-card-title">레시피 관리</div>
                <div class="admin-card-desc">
                    전체 사용자의 레시피를 조회하고,<br />
                    부적절한 레시피를 삭제할 수 있습니다.
                </div>
                <div class="admin-card-info">
                    · 레시피 리스트 / 상세 보기<br />
                    · 레시피 삭제(관리자 권한)
                </div>
            </div>
            <a href="admin_recipes.jsp" class="btn-primary">레시피 관리로 이동</a>
        </div>

        <!-- 상품 관리 -->
        <div class="admin-card">
            <div>
                <div class="admin-card-title">상품 관리</div>
                <div class="admin-card-desc">
                    모든 판매자의 상품을 확인하고,<br />
                    문제 있는 상품을 삭제할 수 있습니다.
                </div>
                <div class="admin-card-info">
                    · 전체 상품 목록 보기<br />
                    · 상품 삭제(관리자 권한)
                </div>
            </div>
            <a href="admin_products.jsp" class="btn-primary">상품 관리로 이동</a>
        </div>

        <!-- 유저 관리 -->
        <div class="admin-card">
            <div>
                <div class="admin-card-title">유저 관리</div>
                <div class="admin-card-desc">
                    가입된 사용자 목록과 역할을 확인하고,<br />
                    필요 시 권한 설정을 검토할 수 있습니다.
                </div>
                <div class="admin-card-info">
                    · 유저 목록 / 역할 확인<br />
                    · (필요 시) 차단/권한 변경 기능 확장 가능
                </div>
            </div>
            <a href="admin_users.jsp" class="btn-primary">유저 관리로 이동</a>
        </div>
    </div>
</div>
</body>
</html>
