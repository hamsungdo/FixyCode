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
            "SELECT p.product_id, p.product_name, p.price, p.unit_quantity, p.is_active, " +
            "       i.name AS ingredient_name, i.default_unit, " +
            "       u.name AS seller_name, u.user_id AS seller_id " +
            "FROM products p " +
            "JOIN ingredients i ON p.ingredient_id = i.ingredient_id " +
            "JOIN users u ON p.seller_id = u.user_id " +
            "ORDER BY p.product_id DESC";

        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>상품 관리</title>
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

        .product-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-top: 14px;
        }

        .product-card {
            background-color: #FFFFFF;
            border-radius: 12px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            padding: 12px 14px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
        }

        .product-main {
            display: flex;
            flex-direction: column;
            gap: 4px;
            min-width: 0;
        }

        .product-name {
            font-size: 14px;
            font-weight: 600;
        }

        .product-meta {
            font-size: 12px;
            color: #555;
        }

        .product-meta span + span::before {
            content: " · ";
            margin: 0 3px;
            color: #AAA;
        }

        .product-price {
            font-size: 13px;
            color: #333;
        }

        .product-status {
            font-size: 11px;
            color: #888;
        }

        .product-actions {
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

        .product-actions form { margin: 0; }
    </style>
</head>
<body>
<div class="admin-container">

    <div class="page-header">
        <div class="page-title">상품 관리</div>
        <div class="page-sub">
            모든 판매자의 상품을 조회하고, 필요 시 삭제할 수 있습니다.<br>
            <a href="admin_index.jsp" class="link-text">← 관리자 대시보드로 돌아가기</a>
        </div>
    </div>

    <div class="product-list">
        <%
            while (rs.next()) {
                int    pid         = rs.getInt("product_id");
                String pname       = rs.getString("product_name");
                int    price       = rs.getInt("price");
                java.math.BigDecimal unitQty = rs.getBigDecimal("unit_quantity");
                int    isActive    = rs.getInt("is_active");
                String ingredient  = rs.getString("ingredient_name");
                String defaultUnit = rs.getString("default_unit");
                String sellerName  = rs.getString("seller_name");
                int    sellerId    = rs.getInt("seller_id");

                if (pname == null)       pname = "";
                if (ingredient == null)  ingredient = "";
                if (defaultUnit == null) defaultUnit = "";
                if (sellerName == null)  sellerName = "";
                String unitQtyStr = (unitQty != null ? unitQty.toPlainString() : "1.00");
        %>
        <div class="product-card">
            <div class="product-main">
                <div class="product-name">[#<%= pid %>] <%= pname %></div>
                <div class="product-meta">
                    <span>재료: <%= ingredient %></span>
                    <span>1개당 <%= unitQtyStr %> <%= defaultUnit %></span>
                    <span>판매자: <%= sellerName %> (ID: <%= sellerId %>)</span>
                </div>
                <div class="product-price">
                    판매가: <%= String.format("%,d", price) %>원
                </div>
                <div class="product-status">
                    상태: <%= (isActive == 1 ? "활성" : "비활성") %>
                </div>
            </div>
            <div class="product-actions">
                <!-- ★ admin_product_delete.jsp에서 삭제 구현 -->
                <form method="post" action="admin_product_delete.jsp"
                      onsubmit="return confirm('이 상품을 정말 삭제할까요?');">
                    <input type="hidden" name="product_id" value="<%= pid %>">
                    <button type="submit" class="btn-danger">상품 삭제</button>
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
    alert('상품 관리 페이지 로딩 중 오류가 발생했습니다.');
    history.back();
</script>
<%
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
