<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
    // 0. 한글 & 세션 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 1. 상품 목록을 담을 간단한 클래스
    class Product {
        int    productId;
        String productName;
        int    price;
        String ingredientName;   // 어떤 재료인지 (양파, 당근 등)
        String unit;             // 기본 단위 (개, g 등)
        String unitQuantityStr;  // 상품 1개당 재료 몇 단위인지 (예: 3.00, 500.00)
    }

    java.util.List<Product> productList = new java.util.ArrayList<Product>();

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // products + ingredients 조인해서 목록 가져오기
        String sql =
            "SELECT p.product_id, p.product_name, p.price, p.unit_quantity, " +
            "       i.name AS ingredient_name, i.default_unit " +
            "FROM products p " +
            "JOIN ingredients i ON p.ingredient_id = i.ingredient_id " +
            "WHERE p.is_active = 1 " +
            "ORDER BY p.product_name ASC";

        pstmt = conn.prepareStatement(sql);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            Product p = new Product();
            p.productId      = rs.getInt("product_id");
            p.productName    = rs.getString("product_name");
            p.price          = rs.getInt("price");
            p.ingredientName = rs.getString("ingredient_name");
            p.unit           = rs.getString("default_unit");

            java.math.BigDecimal uq = rs.getBigDecimal("unit_quantity");
            p.unitQuantityStr = (uq != null ? uq.toPlainString() : "1.00");

            if (p.productName == null)    p.productName    = "";
            if (p.ingredientName == null) p.ingredientName = "";
            if (p.unit == null)           p.unit           = "";

            productList.add(p);
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>상품 목록</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
    body {
        margin: 0;
        font-family: "Noto Sans KR", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
        background-color: #FAFAE2;
    }

    .contaioner {
        width: 393px;
        margin-left: auto;
        margin-right: auto;
        background-color: #FAFAE2;
        min-height: 100vh;
        position: relative;
        padding-bottom: 80px; /* 하단 네비 여유 */
        box-sizing: border-box;
    }

    /* 상단 네비 */
    .topnav {
        position: fixed;
        top: 0;
        left: 50%;
        transform: translateX(-50%);
        width: 393px;
        box-sizing: border-box;
        background-color: #FFFFFF;
        padding: 8px 20px;
        z-index: 1000;
        box-shadow: 0 1px 4px rgba(0,0,0,0.08);
    }

    .top {
        display: grid;
        grid-template-columns: 40px 1fr 40px;
        align-items: center;
        height: 40px;
    }

    .top .text {
        text-align: center;
        font-size: 17px;
        font-weight: 500;
    }

    .top .left img,
    .top .right img {
        display: block;
    }

    /* 하단 네비 */
    .bottom-nav {
        background-color: #FFFFFF;
        position: fixed;
        left: 50%;
        transform: translateX(-50%);
        bottom: 0;
        width: 393px;
        height: 65px;
        border-top-right-radius: 30px;
        border-top-left-radius: 30px;
        display: flex;
        padding-top: 4px;
        padding-right: 31px;
        padding-left: 32px;
        justify-content: center;
        box-shadow: 0 -2px 5px 0 rgba(0, 0, 0, 0.25);
        box-sizing: border-box;
        z-index: 999;
    }

    .bottom-nav .bottom {
        display: flex;
        align-items: center;
        height: 58px;
        gap: 18px;
        margin-top: 0;
    }

    /* 본문 */
    .page-wrapper {
        padding: 90px 20px 0; /* 상단 네비 피해서 시작 */
        box-sizing: border-box;
    }

    .page-title {
        font-size: 20px;
        font-weight: 600;
        margin-bottom: 6px;
    }

    .page-desc {
        font-size: 13px;
        color: #555;
        margin-bottom: 14px;
    }

    .back-link {
        display: inline-block;
        font-size: 13px;
        color: #333;
        margin-bottom: 12px;
        text-decoration: none;
    }

    /* 리스트 영역 */
    .product-list {
        display: flex;
        flex-direction: column;
        gap: 10px;
        margin-top: 6px;
    }

    .product-item {
        display: flex;
        gap: 10px;
        padding: 10px;
        border-radius: 12px;
        background-color: #FFFFFF;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        box-sizing: border-box;
    }

    .product-thumb {
        width: 80px;
        height: 80px;
        border-radius: 12px;
        overflow: hidden;
        background: #eaeaea;
        display: flex;
        align-items: center;
        justify-content: center;
        flex-shrink: 0;
        font-size: 11px;
        color: #666;
    }

    .product-thumb img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    .product-info {
        flex: 1;
        display: flex;
        flex-direction: column;
        gap: 4px;
        min-width: 0;
    }

    .product-name {
        font-weight: 600;
        font-size: 14px;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .product-price {
        color: #e67e22;
        font-weight: 600;
        font-size: 13px;
    }

    .product-meta {
        font-size: 12px;
        color: #555;
        line-height: 1.4;
    }

    .product-actions {
        margin-top: 6px;
        display: flex;
        gap: 6px;
    }

    .product-actions button {
        padding: 5px 10px;
        border-radius: 12px;
        border: none;
        font-size: 12px;
        cursor: pointer;
        white-space: nowrap;
    }

    .btn-cart {
        background: #FFE082;
    }

    .btn-buy {
        background: #D3F36B;
    }

    .empty-text {
        font-size: 12px;
        color: #777;
        padding: 8px 2px;
    }
    </style>
</head>
<body>

<div class="contaioner">
    <!-- 상단 네비 -->
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <img src="../images/topnav/back.svg" alt="뒤로가기"
                     onclick="history.back()" style="cursor:pointer;"/>
            </div>
            <div class="text">스토어</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <!-- 본문 -->
    <div class="page-wrapper">
        <div class="page-title">상품 목록</div>
        <p class="page-desc">
            <strong><%= userName %></strong> 님, 구매할 상품을 선택하세요.
        </p>

        <a href="index.jsp" class="back-link">← 메인으로 돌아가기</a>

        <div class="product-list">
        <%
            if (productList.isEmpty()) {
        %>
            <div class="empty-text">등록된 상품이 없습니다.</div>
        <%
            } else {
                for (Product p : productList) {
                	String imageFileName = String.valueOf(p.productId);
        %>
            <div class="product-item">
                <!-- 상품 이미지 -->
                <div class="product-thumb">
                    <img src="../images/<%= imageFileName %>.png"
                         alt="<%= p.productName %> 이미지"
                         onerror="this.style.display='none'; this.parentNode.textContent='이미지를 찾을 수 없습니다.';">
                </div>

                <!-- 상품 정보 -->
                <div class="product-info">
                    <div class="product-name"><%= p.productName %></div>
                    <div class="product-price"><%= String.format("%,d", p.price) %>원</div>
                    <div class="product-meta">
                        재료: <%= p.ingredientName %><br>
                        1개당: <%= p.unitQuantityStr %> <%= p.unit %>
                    </div>

                    <div class="product-actions">
                        <!-- 장바구니 담기 -->
                        <form method="post" action="cart_add.jsp" style="display:inline;">
                            <input type="hidden" name="product_id" value="<%= p.productId %>">
                            <input type="hidden" name="quantity"   value="1">
                            <button type="submit" class="btn-cart">장바구니</button>
                        </form>

                        <!-- 바로 구매 -->
                        <button type="button" class="btn-buy"
                                onclick="location.href='order_form.jsp?product_id=<%= p.productId %>'">
                            바로 구매
                        </button>
                    </div>
                </div>
            </div>
        <%
                } // end for
            } // end else
        %>
        </div>
    </div>

    <!-- 하단 네비 -->
    <div class="bottom-nav">
        <nav class="bottom">
            <a href="index.jsp"><img src="../images/bottomnav/homeSelected.svg" alt=""/></a>
            <a href="recipe_list.jsp"><img src="../images/bottomnav/recipe.svg" alt=""/></a>
            <a href="product_list.jsp"><img src="../images/bottomnav/buy.svg" alt=""/></a>
            <a href="story.html"><img src="../images/bottomnav/story.svg" alt=""/></a>
        </nav>
    </div>
</div>

</body>
</html>
