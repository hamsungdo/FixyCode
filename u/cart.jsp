<!DOCTYPE html>
<html lang="ko">
<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    class CartRow {
        int cartItemId;
        int productId;
        String productName;
        int price;
        int quantity;
        String ingredientName;
        String unit;
        String unitQuantityStr;
        int subtotal;
    }

    java.util.List<CartRow> cartList = new java.util.ArrayList<CartRow>();
    int totalPrice = 0;

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql =
            "SELECT c.cart_item_id, c.product_id, c.quantity, " +
            "       p.product_name, p.price, p.unit_quantity, " +
            "       i.name AS ingredient_name, i.default_unit " +
            "FROM cart_items c " +
            "JOIN products p ON c.product_id = p.product_id " +
            "JOIN ingredients i ON p.ingredient_id = i.ingredient_id " +
            "WHERE c.user_id = ? " +
            "ORDER BY c.cart_item_id ASC";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            CartRow row = new CartRow();
            row.cartItemId     = rs.getInt("cart_item_id");
            row.productId      = rs.getInt("product_id");
            row.productName    = rs.getString("product_name");
            row.price          = rs.getInt("price");
            row.quantity       = rs.getInt("quantity");
            row.ingredientName = rs.getString("ingredient_name");
            row.unit           = rs.getString("default_unit");

            java.math.BigDecimal uq = rs.getBigDecimal("unit_quantity");
            row.unitQuantityStr = (uq != null ? uq.toPlainString() : "1.00");

            if (row.productName == null)    row.productName    = "";
            if (row.ingredientName == null) row.ingredientName = "";
            if (row.unit == null)           row.unit           = "";

            row.subtotal = row.price * row.quantity;
            totalPrice  += row.subtotal;

            cartList.add(row);
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>

<head>
    <meta charset="UTF-8">
    <title>장바구니</title>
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
        padding-bottom: 80px; /* 하단 네비 높이만큼 여유 */
        box-sizing: border-box;
    }

    /* 상단 네비 (다른 페이지랑 공통) */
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

    /* 하단 네비 (다른 페이지랑 공통) */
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

    /* 본문 공통 레이아웃 */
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
        margin-bottom: 10px;
    }

    .back-link {
        display: inline-block;
        font-size: 13px;
        color: #333;
        margin-bottom: 8px;
        text-decoration: none;
    }

    .back-link::before {
        content: "← ";
    }

    /* 장바구니 리스트 전체 */
    .cart-list {
        display: flex;
        flex-direction: column;
        gap: 10px;
        margin-top: 8px;
    }

    /* 각 상품 카드 – recipe_list의 카드랑 거의 동일 */
    .cart-row {
        display: flex;
        gap: 10px;
        padding: 10px;
        border-radius: 12px;
        background-color: #FFFFFF;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        box-sizing: border-box;
    }

    /* 상품 이미지 썸네일 */
    .product-image {
        width: 80px;
        height: 80px;
        border-radius: 12px;
        overflow: hidden;
        background: #eaeaea;
        flex-shrink: 0;
    }

    .product-image img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    /* 정보 영역 */
    .cart-info {
        flex: 1;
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

    .price-line {
        font-size: 12px;
        color: #333;
    }

    .meta-line {
        font-size: 11px;
        color: #666;
    }

    .subtotal-line {
        font-size: 13px;
        font-weight: 600;
        color: #e67e22;
        margin-top: 2px;
    }

    .empty-text {
        font-size: 13px;
        color: #777;
        padding: 12px 4px;
    }

    /* 총액 & 주문 버튼 */
    .total-box {
        margin-top: 14px;
        padding: 12px;
        border-radius: 12px;
        background: #FFFFFF;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        font-size: 14px;
        font-weight: 600;
        text-align: right;
    }

    .orders-submit-box {
        margin-top: 10px;
        text-align: right;
    }

    .orders-submit-box button {
        padding: 8px 16px;
        border-radius: 18px;
        border: none;
        background: #D3F36B;
        font-size: 13px;
        cursor: pointer;
    }

    .orders-submit-box button:hover {
        background: #c3e55b;
    }
    
        /* 장바구니 내 액션 버튼 영역 */
    .cart-actions {
        margin-top: 6px;
        display: flex;
        gap: 6px;
        align-items: center;
        flex-wrap: wrap;
    }

    .cart-actions form {
        display: flex;
        gap: 4px;
        align-items: center;
    }

    .cart-actions input[type="number"] {
        width: 52px;
        padding: 3px 4px;
        font-size: 12px;
        border-radius: 8px;
        border: 1px solid #ccc;
        text-align: center;
        box-sizing: border-box;
    }

    .btn-update,
    .btn-delete {
        padding: 4px 8px;
        border-radius: 10px;
        border: none;
        font-size: 11px;
        cursor: pointer;
        white-space: nowrap;
    }

    .btn-update {
        background: #FFE082;
    }

    .btn-delete {
        background: #FFCDD2;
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
            <div class="text">장바구니</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <!-- 본문 -->
    <div class="page-wrapper">
        <div class="page-title">장바구니</div>
        <p class="page-desc">
            <strong><%= userName %></strong> 님의 장바구니입니다.
        </p>

        <a href="product_list.jsp" class="back-link">상품 더 보러가기</a>

        <hr style="border:none; border-top:1px solid #ddd; margin:8px 0 12px 0;" />

        <%
            if (cartList.isEmpty()) {
        %>
            <div class="empty-text">장바구니에 담긴 상품이 없습니다.</div>
        <%
            } else {
        %>
        <div class="cart-list">
        <%
                for (CartRow row : cartList) {
                    String imageFileName = row.productName;  // ../images/products/상품명.jpg 기준
        %>
            <div class="cart-row">
                <div class="product-image">
                    <img src="../images/products/<%= imageFileName %>.jpg"
                         alt="<%= row.productName %> 이미지"
                         onerror="this.style.display='none'; this.parentNode.textContent='이미지 없음';">
                </div>
                <div class="cart-info">
                    <div class="product-name"><%= row.productName %></div>
                    <div class="price-line">
                        단가: <%= String.format("%,d", row.price) %>원
                        &nbsp;×&nbsp; 수량: <%= row.quantity %>개
                    </div>
                    <div class="meta-line">
                        재료: <%= row.ingredientName %> /
                        1개당 <%= row.unitQuantityStr %> <%= row.unit %>
                    </div>
                    <div class="subtotal-line">
                        소계: <%= String.format("%,d", row.subtotal) %>원
                    </div>
                </div>
                                    <!-- 수량 수정 / 삭제 버튼들 -->
                    <div class="cart-actions">
                        <!-- 🔧 수량 수정 -->
                        <form method="post" action="cart_update.jsp">
                            <!-- 어떤 장바구니 항목인지 식별 -->
                            <input type="hidden" name="cart_item_id" value="<%= row.cartItemId %>">
                            <!-- 새 수량 입력 -->
                            <input type="number" name="quantity" value="<%= row.quantity %>" min="0">
                            <button type="submit" class="btn-update">수량 수정</button>
                        </form>

                        <!-- 🗑 삭제 -->
                        <form method="post" action="cart_delete.jsp"
                              onsubmit="return confirm('이 상품을 장바구니에서 삭제할까요?');">
                            <input type="hidden" name="cart_item_id" value="<%= row.cartItemId %>">
                            <button type="submit" class="btn-delete">삭제</button>
                        </form>
                    </div>
                
            </div>
        <%
                } // end for
        %>
        </div>

        <div class="total-box">
            총 주문 예상 금액: <%= String.format("%,d", totalPrice) %>원
        </div>

        <div class="orders-submit-box">
            <form method="post" action="order_from_cart.jsp">
                <button type="submit">장바구니 전체 주문하기</button>
            </form>
        </div>
        <%
            } // end if-else
        %>
    </div>

    <!-- 하단 네비 (필요하면 아이콘 파일명만 바꿔줘) -->
    <div class="bottom-nav">
        <nav class="bottom">
            <a href="index.jsp"><img src="../images/bottomnav/home.svg" alt="홈"></a>
            <a href="recipe_list.jsp"><img src="../images/bottomnav/recipe.svg" alt="레시피"></a>
            <a href="product_list.jsp"><img src="../images/bottomnav/buySelected.svg" alt="구매"></a>
            <a href="story.html"><img src="../images/bottomnav/story.svg" alt="스토리"></a>
        </nav>
    </div>
</div>

</body>
</html>
