<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*, java.math.*" %>

<%
    // 0. 한글 & 세션 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 1. 장바구니 데이터를 담을 클래스
    class CartRow {
        int cartItemId;
        int productId;
        String productName;
        int price;            // 상품 단가
        int quantity;         // 장바구니에 담긴 개수
        int ingredientId;
        String ingredientName;
        String unit;          // 기본 단위 (개, g 등)
        BigDecimal unitQuantity; // 상품 1개당 재료 양
        int subtotal;         // price * quantity
    }

    List<CartRow> cartList = new ArrayList<CartRow>();
    int totalPrice = 0;   // 장바구니 전체 금액

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    String message = null;       // 결과 메시지
    Integer newOrderId = null;   // 생성된 주문 번호 (성공 시)
    boolean processed = false;   // POST로 주문 처리 시 true

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // ============================
        // (1) 현재 장바구니 내용 조회
        // ============================
        String sql =
            "SELECT c.cart_item_id, c.product_id, c.quantity, " +
            "       p.product_name, p.price, p.unit_quantity, " +
            "       i.ingredient_id, i.name AS ingredient_name, i.default_unit " +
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
            row.ingredientId   = rs.getInt("ingredient_id");
            row.ingredientName = rs.getString("ingredient_name");
            row.unit           = rs.getString("default_unit");
            row.unitQuantity   = rs.getBigDecimal("unit_quantity");

            if (row.productName == null)    row.productName    = "";
            if (row.ingredientName == null) row.ingredientName = "";
            if (row.unit == null)           row.unit           = "";
            if (row.unitQuantity == null)   row.unitQuantity   = BigDecimal.ONE;

            row.subtotal = row.price * row.quantity;
            totalPrice  += row.subtotal;

            cartList.add(row);
        }

        rs.close();
        pstmt.close();

        // ============================
        // (2) POST 요청이면 실제 주문 생성
        // ============================
        String method = request.getMethod();  // "GET" 또는 "POST"

        if ("POST".equalsIgnoreCase(method)) {
            processed = true;

            if (cartList.isEmpty()) {
                message = "장바구니에 담긴 상품이 없습니다.";
            } else {
                // 주문 + 주문상세 + lots + 장바구니 비우기까지 한 트랜잭션
                conn.setAutoCommit(false);

                // 1) orders INSERT
                String sqlOrder =
                    "INSERT INTO orders (user_id, status, total_price) " +
                    "VALUES (?, 'PAID', ?)";
                PreparedStatement pstmtOrder = conn.prepareStatement(
                    sqlOrder,
                    Statement.RETURN_GENERATED_KEYS
                );
                pstmtOrder.setInt(1, userId);
                pstmtOrder.setInt(2, totalPrice);
                pstmtOrder.executeUpdate();

                ResultSet rsKey = pstmtOrder.getGeneratedKeys();
                int orderId = 0;
                if (rsKey.next()) {
                    orderId = rsKey.getInt(1);
                }
                rsKey.close();
                pstmtOrder.close();

                if (orderId <= 0) {
                    conn.rollback();
                    message = "주문 번호 생성에 실패했습니다.";
                } else {
                    // 2) order_items INSERT
                    String sqlOrderItem =
                        "INSERT INTO order_items (order_id, product_id, quantity, unit_price) " +
                        "VALUES (?, ?, ?, ?)";
                    PreparedStatement pstmtItem = conn.prepareStatement(sqlOrderItem);

                    // 3) lots INSERT
                    String sqlLot =
                        "INSERT INTO lots (" +
                        "  user_id, ingredient_id, quantity, " +
                        "  received_date, expiry_date, recommended_date, " +
                        "  quality_code, status_code" +
                        ") VALUES (" +
                        "  ?, ?, ?, CURDATE(), NULL, NULL, 1, 1" +
                        ")";
                    PreparedStatement pstmtLot = conn.prepareStatement(sqlLot);

                    for (CartRow row : cartList) {
                        // order_items
                        pstmtItem.setInt(1, orderId);
                        pstmtItem.setInt(2, row.productId);
                        pstmtItem.setInt(3, row.quantity);
                        pstmtItem.setInt(4, row.price);
                        pstmtItem.addBatch();

                        // lots (상품 1개당 재료양 × 수량)
                        BigDecimal qtyBD    = new BigDecimal(row.quantity);
                        BigDecimal totalQty = row.unitQuantity.multiply(qtyBD);

                        pstmtLot.setInt(1, userId);
                        pstmtLot.setInt(2, row.ingredientId);
                        pstmtLot.setBigDecimal(3, totalQty);
                        pstmtLot.addBatch();
                    }

                    pstmtItem.executeBatch();
                    pstmtLot.executeBatch();
                    pstmtItem.close();
                    pstmtLot.close();

                    // 4) cart_items 비우기
                    String sqlClearCart =
                        "DELETE FROM cart_items WHERE user_id = ?";
                    PreparedStatement pstmtClear = conn.prepareStatement(sqlClearCart);
                    pstmtClear.setInt(1, userId);
                    pstmtClear.executeUpdate();
                    pstmtClear.close();

                    conn.commit();
                    conn.setAutoCommit(true);

                    newOrderId = orderId;
                    message = "장바구니에 담긴 상품으로 주문이 완료되었습니다. 주문 번호: " + orderId;
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        if (conn != null) {
            try { conn.rollback(); } catch (Exception ignore) {}
        }
        if (message == null) {
            message = "장바구니 주문 처리 중 오류가 발생했습니다.";
        }
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }

    // 메시지 CSS 클래스
    String cssClass = null;
    if (message != null) {
        if (message.startsWith("장바구니에 담긴 상품으로 주문이 완료되었습니다.")) {
            cssClass = "message";
        } else {
            cssClass = "error";
        }
    }
%>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>장바구니 주문</title>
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
        padding-bottom: 80px;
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
    .top .right img { display:block; }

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
        padding: 90px 20px 0;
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

    .back-links {
        font-size: 13px;
        margin-bottom: 8px;
    }
    .back-links a {
        color: #333;
        text-decoration: none;
        margin-right: 6px;
    }
    .back-links a::before {
        content: "← ";
    }

    /* 장바구니 리스트 */
    .section-title {
        font-size: 14px;
        font-weight: 600;
        margin: 10px 0 6px;
    }

    .cart-list {
        display: flex;
        flex-direction: column;
        gap: 10px;
    }

    .cart-row {
        display: flex;
        gap: 12px;
        padding: 12px;
        background: #FFFFFF;
        border-radius: 14px;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        box-sizing: border-box;
    }

    .product-image {
        width: 90px;
        height: 90px;
        border-radius: 10px;
        overflow: hidden;
        background: #eaeaea;
        flex-shrink: 0;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 11px;
        color: #666;
    }
    .product-image img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    .cart-info {
        flex: 1;
        display: flex;
        flex-direction: column;
        gap: 4px;
        font-size: 12px;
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
        font-size: 12px;
        color: #555;
    }
    .subtotal-line {
        font-weight: 600;
        color: #e67e22;
        margin-top: 2px;
    }

    .total-box {
        margin-top: 12px;
        padding: 10px 12px;
        background: #FFFFFF;
        border-radius: 14px;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        font-size: 14px;
        font-weight: 600;
    }

    .message {
        margin-top: 10px;
        font-size: 13px;
        color: #2c7a7b;
    }
    .error {
        margin-top: 10px;
        font-size: 13px;
        color: #e53935;
    }

    .btn-area {
        margin-top: 12px;
    }
    .btn-area form button {
        padding: 8px 16px;
        border-radius: 18px;
        border: none;
        background: #D3F36B;
        font-size: 13px;
        cursor: pointer;
    }
    .btn-area form button:hover {
        background: #c3e55b;
    }
    .btn-links {
        font-size: 13px;
        margin-top: 8px;
    }
    .btn-links a {
        color: #333;
        text-decoration: none;
        margin-right: 8px;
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
            <div class="text">장바구니 주문</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <div class="page-wrapper">
        <div class="page-title">장바구니 주문</div>
        <p class="page-desc">
            <strong><%= userName %></strong> 님의 장바구니를 주문합니다.
        </p>

        <div class="back-links">
            <a href="cart.jsp">장바구니로 돌아가기</a>
            <a href="product_list.jsp">상품 더 보러가기</a>
        </div>

<%
        if (message != null) {
%>
        <p class="<%= cssClass %>"><%= message %></p>
<%
        }

        if (cartList.isEmpty()) {
%>
        <p style="font-size:13px;">장바구니에 담긴 상품이 없습니다.</p>
<%
        } else {
%>
        <div class="section-title">
            <%= (processed && newOrderId != null) ? "이번 주문에 포함된 상품" : "장바구니 주문 미리보기" %>
        </div>

        <div class="cart-list">
<%
            for (CartRow row : cartList) {
                String imageFileName = row.productName;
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
                        × 수량: <%= row.quantity %>개
                    </div>
                    <div class="meta-line">
                        재료: <%= row.ingredientName %> /
                        1개당: <%= row.unitQuantity.toPlainString() %> <%= row.unit %>
                    </div>
                    <div class="subtotal-line">
                        소계: <%= String.format("%,d", row.subtotal) %>원
                    </div>
                </div>
            </div>
<%
            } // for
%>
        </div>

        <div class="total-box">
            총 금액: <%= String.format("%,d", totalPrice) %>원
        </div>

<%
            if (!processed || newOrderId == null) {
%>
        <div class="btn-area">
            <form method="post" action="order_from_cart.jsp">
                <button type="submit">장바구니 전체 주문하기</button>
            </form>
        </div>
<%
            } else {
%>
        <div class="btn-links">
            <a href="index.jsp">내 냉장고 메인으로 가기</a>
            <a href="product_list.jsp">다른 상품 보러가기</a>
        </div>
<%
            }
        } // 장바구니가 비어있지 않을 때
%>
    </div>

    <!-- 하단 네비 -->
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
