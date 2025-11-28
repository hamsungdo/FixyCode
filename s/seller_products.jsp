<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    // ★ 로그인 / 역할 체크
    Integer userId   = (Integer) session.getAttribute("user_id");
    Integer roleId   = (Integer) session.getAttribute("role_id");
    String  userName = (String) session.getAttribute("user_name");

    if (userId == null || roleId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }
    // SELLER만 접근 (원하면 ADMIN도 허용 가능)
    if (roleId != 2) {
        response.sendRedirect("../u/index.jsp");
        return;
    }

    String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
    String dbUser = "root";
    String dbPass = "root";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    String message = null;
    String error   = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // ★ 내 상품 목록만 조회
        String sqlList =
            "SELECT p.product_id, p.product_name, p.price, p.unit_quantity, p.is_active, " +
            "       i.name AS ingredient_name, i.default_unit " +
            "FROM products p " +
            "JOIN ingredients i ON p.ingredient_id = i.ingredient_id " +
            "WHERE p.seller_id = ? " +
            "ORDER BY p.product_id DESC";

        pstmt = conn.prepareStatement(sqlList);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>판매자 센터</title>
    <style>
        body {
            margin: 0;
            font-family: "Noto Sans KR", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
            background-color: #FAFAE2;
        }

        .seller-container {
            max-width: 960px;
            margin: 30px auto 40px auto;
            padding: 0 20px;
            box-sizing: border-box;
        }

        /* 상단 인사 카드 */
        .seller-header-card {
            background-color: #FFFFFF;
            border-radius: 18px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            padding: 18px 20px;
            margin-bottom: 20px;
        }

        .seller-title {
            font-size: 20px;
            font-weight: 700;
            margin-bottom: 4px;
        }

        .seller-sub {
            font-size: 13px;
            color: #555;
            margin-bottom: 8px;
        }

        .seller-sub strong {
            font-weight: 700;
        }

        .seller-header-actions {
            font-size: 12px;
        }

        .link-text {
            font-size: 12px;
            color: #555;
            text-decoration: none;
        }
        .link-text:hover {
            text-decoration: underline;
        }

        /* 섹션 상단(타이틀 + 버튼) */
        .section-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 10px;
            margin-bottom: 8px;
        }

        .section-title {
            font-size: 16px;
            font-weight: 600;
        }

        .btn-primary {
            display: inline-block;
            padding: 7px 14px;
            font-size: 13px;
            border-radius: 18px;
            border: none;
            background: #D3F36B;
            color: #333;
            text-decoration: none;
            cursor: pointer;
        }

        .btn-primary:hover {
            background: #c3e55b;
        }

        /* 메시지 박스 */
        .msg {
            margin: 10px 0;
            padding: 8px 10px;
            border-radius: 10px;
            font-size: 13px;
        }
        .msg.ok {
            background-color: #E0FFE0;
            border: 1px solid #00A000;
            color: #205020;
        }
        .msg.err {
            background-color: #FFE0E0;
            border: 1px solid #CC0000;
            color: #802020;
        }

        /* 상품 카드 리스트 (cart와 비슷한 카드 스타일) */
        .product-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-top: 6px;
        }

        .product-card {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            padding: 12px 14px;
            background-color: #FFFFFF;
            border-radius: 12px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            box-sizing: border-box;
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
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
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

        .product-price-line {
            font-size: 13px;
            color: #333;
        }

        .product-status {
            font-size: 11px;
            color: #888;
        }

        /* 오른쪽 버튼 영역 */
        .product-actions {
            display: flex;
            flex-direction: column;
            gap: 6px;
            margin-left: 16px;
            flex-shrink: 0;
        }

        .btn-outline,
        .btn-danger {
            display: inline-block;
            padding: 5px 10px;
            font-size: 11px;
            border-radius: 16px;
            border: none;
            cursor: pointer;
            white-space: nowrap;
        }

        .btn-outline {
            background: #FFE082;
        }

        .btn-outline:hover {
            background: #FFD54F;
        }

        .btn-danger {
            background: #FFCDD2;
        }

        .btn-danger:hover {
            background: #EF9A9A;
        }

        .product-actions form {
            margin: 0;
        }

        .empty-text {
            margin-top: 8px;
            font-size: 13px;
            color: #777;
            padding: 10px 4px;
        }
    </style>
</head>
<body>
<div class="seller-container">

    <!-- 상단 인사 카드 -->
    <div class="seller-header-card">
        <div class="seller-title">판매자 센터</div>
        <div class="seller-sub">
            안녕하세요, <strong><%= userName %></strong> 님!<br />
            현재 판매 중인 상품을 확인하고 수정·삭제할 수 있습니다.
        </div>
        <div class="seller-header-actions">
            <a href="../u/index.jsp" class="link-text">← 사용자 메인으로 돌아가기</a>
        </div>
    </div>

    <!-- 섹션 상단 -->
    <div class="section-top">
        <div class="section-title">판매 중인 상품</div>
        <!-- 새 상품 등록 페이지 이름에 맞게 수정 -->
        <a href="seller_product_new.jsp" class="btn-primary">+ 새 상품 등록하기</a>
    </div>

    <% if (message != null) { %>
        <div class="msg ok"><%= message %></div>
    <% } %>
    <% if (error != null) { %>
        <div class="msg err"><%= error %></div>
    <% } %>

    <!-- 상품 카드 리스트 -->
    <div class="product-list">
        <%
            int rowCount = 0;
            while (rs.next()) {
                rowCount++;

                int    pid           = rs.getInt("product_id");
                String pname         = rs.getString("product_name");
                String ingredient    = rs.getString("ingredient_name");
                String defaultUnit   = rs.getString("default_unit");
                int    price         = rs.getInt("price");
                java.math.BigDecimal unitQty = rs.getBigDecimal("unit_quantity");
                int    isActive      = rs.getInt("is_active");

                if (pname == null)       pname = "";
                if (ingredient == null)  ingredient = "";
                if (defaultUnit == null) defaultUnit = "";
                String unitQtyStr = (unitQty != null ? unitQty.toPlainString() : "1.00");
        %>
        <div class="product-card">
            <div class="product-main">
                <div class="product-name"><%= pname %></div>
                <div class="product-meta">
                    <span>재료: <%= ingredient %></span>
                    <span>1개당 <%= unitQtyStr %> <%= defaultUnit %></span>
                </div>
                <div class="product-price-line">
                    판매가: <%= String.format("%,d", price) %>원
                </div>
                <div class="product-status">
                    상태: <%= (isActive == 1 ? "활성" : "비활성") %>
                </div>
            </div>

            <div class="product-actions">
                <!-- 수정 페이지로 이동 (파일명에 맞게 수정) -->
                <a href="seller_product_edit.jsp?product_id=<%= pid %>" class="btn-outline">상품 정보 수정</a>

                <!-- 삭제는 POST로 별도 JSP 처리 (파일명에 맞게 수정) -->
                <form method="post" action="seller_product_delete.jsp"
                      onsubmit="return confirm('정말 이 상품을 삭제할까요?');">
                    <input type="hidden" name="product_id" value="<%= pid %>">
                    <button type="submit" class="btn-danger">상품 삭제</button>
                </form>
            </div>
        </div>
        <%
            } // while

            if (rowCount == 0) {
        %>
        <div class="empty-text">
            현재 등록된 상품이 없습니다.<br>
            오른쪽 상단의 <strong>[+ 새 상품 등록하기]</strong> 버튼을 눌러 첫 상품을 등록해보세요!
        </div>
        <%
            }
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
        alert('판매자 페이지 로딩 중 오류가 발생했습니다.');
        history.back();
    </script>
<%
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
