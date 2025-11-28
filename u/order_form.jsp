<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*, java.math.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>상품 주문</title>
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
        padding-bottom: 80px; /* 하단 네비 공간 */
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

    /* 본문 영역 */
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

    /* 상품 카드 (이미지 + 정보) */
    .product-card {
        display: flex;
        gap: 12px;
        padding: 12px;
        background: #FFFFFF;
        border-radius: 14px;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        box-sizing: border-box;
        margin-bottom: 14px;
    }

    .product-image {
        width: 110px;
        height: 110px;
        border-radius: 12px;
        overflow: hidden;
        background: #eaeaea;
        flex-shrink: 0;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 12px;
        color: #666;
    }

    .product-image img {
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
        font-size: 15px;
        font-weight: 600;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .product-price {
        font-size: 14px;
        color: #e67e22;
        font-weight: 600;
    }

    .product-meta {
        font-size: 12px;
        color: #555;
        line-height: 1.4;
    }

    /* 주문 폼 카드 */
    .order-card {
        margin-top: 10px;
        padding: 12px;
        background: #FFFFFF;
        border-radius: 14px;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        box-sizing: border-box;
        font-size: 13px;
    }

    .order-card label {
        font-size: 13px;
    }

    .order-card input[type="number"] {
        width: 80px;
        height: 30px;
        border-radius: 16px;
        border: 1px solid #ccc;
        padding: 0 8px;
        box-sizing: border-box;
        margin-left: 4px;
        margin-right: 8px;
    }

    .order-card button {
        padding: 6px 14px;
        border-radius: 16px;
        border: none;
        background: #D3F36B;
        font-size: 13px;
        cursor: pointer;
    }

    .order-card button:hover {
        background: #c3e55b;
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

    .links-after {
        margin-top: 10px;
        font-size: 13px;
    }
    .links-after a {
        display: block;
        color: #333;
        text-decoration: none;
        margin-bottom: 4px;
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
            <div class="text">상품 주문</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <div class="page-wrapper">
<%
        // 0. 한글 & 세션 체크
        request.setCharacterEncoding("UTF-8");

        Integer userId   = (Integer)session.getAttribute("user_id");
        String  userName = (String)session.getAttribute("user_name");

        if (userId == null) {
            response.sendRedirect("../login.jsp");
            return;
        }

        // 1. product_id 파라미터 받기 (GET/POST 공통)
        String productIdParam = request.getParameter("product_id");
        int productId = 0;
        try {
            if (productIdParam != null) {
                productId = Integer.parseInt(productIdParam);
            }
        } catch (NumberFormatException e) {
            productId = 0;
        }

        if (productId <= 0) {
%>
        <div class="page-title">상품 주문</div>
        <p class="page-desc"><strong><%= userName %></strong> 님, 잘못된 상품 번호입니다.</p>
        <p><a href="product_list.jsp" class="back-link">상품 목록으로 돌아가기</a></p>
<%
            return;
        }

        // 2. 상품 정보 변수
        String productName     = null;
        int    price           = 0;
        int    ingredientId    = 0;
        String ingredientName  = null;
        String unit            = null;
        BigDecimal unitQuantity = null;

        // 3. 주문 처리 메시지 / 주문번호
        String  message   = null;
        Integer newOrderId = null;

        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        try {
            String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
            String dbUser = "root";
            String dbPass = "root";

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, dbUser, dbPass);

            // (1) 상품 정보 조회
            String sqlProduct =
                "SELECT p.product_id, p.product_name, p.price, p.unit_quantity, " +
                "       i.ingredient_id, i.name AS ingredient_name, i.default_unit " +
                "FROM products p " +
                "JOIN ingredients i ON p.ingredient_id = i.ingredient_id " +
                "WHERE p.product_id = ?";

            pstmt = conn.prepareStatement(sqlProduct);
            pstmt.setInt(1, productId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                productName     = rs.getString("product_name");
                price           = rs.getInt("price");
                ingredientId    = rs.getInt("ingredient_id");
                ingredientName  = rs.getString("ingredient_name");
                unit            = rs.getString("default_unit");
                unitQuantity    = rs.getBigDecimal("unit_quantity");
            } else {
%>
        <div class="page-title">상품 주문</div>
        <p class="page-desc"><strong><%= userName %></strong> 님, 해당 상품을 찾을 수 없습니다.</p>
        <p><a href="product_list.jsp" class="back-link">상품 목록으로 돌아가기</a></p>
<%
                return;
            }

            if (productName == null)     productName    = "";
            if (ingredientName == null)  ingredientName = "";
            if (unit == null)            unit           = "";
            if (unitQuantity == null)    unitQuantity   = BigDecimal.ONE;

            // (2) POST 요청이면 주문 처리
            String method = request.getMethod();

            if ("POST".equalsIgnoreCase(method)) {
                String qtyParam = request.getParameter("quantity");
                int orderQty = 0;
                try {
                    if (qtyParam != null) {
                        orderQty = Integer.parseInt(qtyParam);
                    }
                } catch (NumberFormatException e) {
                    orderQty = 0;
                }

                if (orderQty <= 0) {
                    message = "수량을 1 이상 입력해주세요.";
                } else {
                    int totalPrice = price * orderQty;

                    // 주문 + order_items + lots INSERT 트랜잭션
                    conn.setAutoCommit(false);

                    // 1) orders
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
                        // 2) order_items
                        String sqlOrderItem =
                            "INSERT INTO order_items (order_id, product_id, quantity, unit_price) " +
                            "VALUES (?, ?, ?, ?)";
                        PreparedStatement pstmtItem = conn.prepareStatement(sqlOrderItem);
                        pstmtItem.setInt(1, orderId);
                        pstmtItem.setInt(2, productId);
                        pstmtItem.setInt(3, orderQty);
                        pstmtItem.setInt(4, price);
                        pstmtItem.executeUpdate();
                        pstmtItem.close();

                        // 3) lots (냉장고 재고 추가)
                        BigDecimal orderQtyBD    = new BigDecimal(orderQty);
                        BigDecimal totalQuantity = unitQuantity.multiply(orderQtyBD);

                        String sqlLot =
                            "INSERT INTO lots (" +
                            "  user_id, ingredient_id, quantity, " +
                            "  received_date, expiry_date, recommended_date, " +
                            "  quality_code, status_code" +
                            ") VALUES (" +
                            "  ?, ?, ?, CURDATE(), NULL, NULL, 1, 1" +
                            ")";

                        PreparedStatement pstmtLot = conn.prepareStatement(sqlLot);
                        pstmtLot.setInt(1, userId);
                        pstmtLot.setInt(2, ingredientId);
                        pstmtLot.setBigDecimal(3, totalQuantity);
                        pstmtLot.executeUpdate();
                        pstmtLot.close();

                        conn.commit();
                        newOrderId = orderId;
                        message = "주문이 완료되었습니다. 주문 번호: " + orderId;
                    }

                    conn.setAutoCommit(true);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            if (conn != null) {
                try { conn.rollback(); } catch (Exception ignore) {}
            }
            if (message == null) {
                message = "주문 처리 중 오류가 발생했습니다.";
            }
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignore) {}
            try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
            try { if (conn != null) conn.close(); } catch (Exception ignore) {}
        }

        String cssClass = null;
        if (message != null) {
            if (message.startsWith("주문이 완료되었습니다.")) {
                cssClass = "message";
            } else {
                cssClass = "error";
            }
        }
%>

        <div class="page-title">상품 주문</div>
        <p class="page-desc">
            <strong><%= userName %></strong> 님, 선택한 상품을 확인하고 주문해주세요.
        </p>
        <a href="product_list.jsp" class="back-link">상품 목록으로 돌아가기</a>

        <!-- 상품 카드 -->
        <div class="product-card">
            <div class="product-image">
                <img src="../images/products/<%= productName %>.jpg"
                     alt="<%= productName %> 이미지"
                     onerror="this.style.display='none'; this.parentNode.textContent='이미지 없음';">
            </div>
            <div class="product-info">
                <div class="product-name"><%= productName %></div>
                <div class="product-price"><%= String.format("%,d", price) %>원</div>
                <div class="product-meta">
                    재료: <%= ingredientName %><br>
                    1개당: <%= unitQuantity.toPlainString() %> <%= unit %>
                </div>
            </div>
        </div>

        <!-- 주문 폼 / 메시지 -->
        <div class="order-card">
<%
        if (newOrderId != null) {
%>
            <p class="<%= cssClass %>"><%= message %></p>
            <div class="links-after">
                <a href="product_list.jsp">다른 상품 보러가기</a>
                <a href="index.jsp">내 냉장고 메인으로 가기</a>
            </div>
<%
        } else {
            if (message != null) {
%>
            <p class="<%= cssClass %>"><%= message %></p>
<%
            }
%>
            <form method="post" action="order_form.jsp">
                <input type="hidden" name="product_id" value="<%= productId %>">
                <label>수량
                    <input type="number" name="quantity" value="1" min="1" step="1">
                </label>
                <button type="submit">주문하기</button>
            </form>
<%
        }
%>
        </div>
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
