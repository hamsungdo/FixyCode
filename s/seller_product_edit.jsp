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
    if (roleId != 2) {
        response.sendRedirect("../u/index.jsp");
        return;
    }

    String productIdStr = request.getParameter("product_id");
    if (productIdStr == null || productIdStr.trim().isEmpty()) {
%>
<script>
    alert('상품 ID가 없습니다.');
    history.back();
</script>
<%
        return;
    }
    int productId = Integer.parseInt(productIdStr);

    String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
    String dbUser = "root";
    String dbPass = "root";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    String error = null;

    // 화면에 채워 넣을 값들
    int ingredientId = 0;
    String productNameVal = "";
    String descriptionVal = "";
    int priceVal = 0;
    java.math.BigDecimal unitQtyVal = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String method = request.getMethod();

        // ★ POST면 → UPDATE 처리 먼저
        if ("POST".equalsIgnoreCase(method)) {
            String ingredientIdStr = request.getParameter("ingredient_id");
            String productName     = request.getParameter("product_name");
            String description     = request.getParameter("description");
            String priceStr        = request.getParameter("price");
            String unitQtyStr      = request.getParameter("unit_quantity");

            if (ingredientIdStr == null || productName == null || priceStr == null || unitQtyStr == null ||
                ingredientIdStr.trim().isEmpty() || productName.trim().isEmpty() ||
                priceStr.trim().isEmpty() || unitQtyStr.trim().isEmpty()) {

                error = "필수 입력값을 모두 채워주세요.";
            } else {
                int ingId = Integer.parseInt(ingredientIdStr);
                int price = Integer.parseInt(priceStr);
                java.math.BigDecimal unitQty = new java.math.BigDecimal(unitQtyStr);

                String sqlUpdate =
                    "UPDATE products " +
                    "SET ingredient_id = ?, product_name = ?, description = ?, price = ?, unit_quantity = ? " +
                    "WHERE product_id = ? AND seller_id = ?";

                pstmt = conn.prepareStatement(sqlUpdate);
                pstmt.setInt(1, ingId);
                pstmt.setString(2, productName);
                pstmt.setString(3, description);
                pstmt.setInt(4, price);
                pstmt.setBigDecimal(5, unitQty);
                pstmt.setInt(6, productId);
                pstmt.setInt(7, userId);

                int updated = pstmt.executeUpdate();
                pstmt.close();
                pstmt = null;

                if (updated > 0) {
%>
<script>
    alert('상품 정보가 수정되었습니다.');
    location.href = 'seller_products.jsp';
</script>
<%
                    return;
                } else {
                    error = "수정에 실패했습니다. (본인 상품이 아닐 수 있습니다.)";
                }
            }
        }

        // ★ 현재 상품 정보 다시 조회 (화면에 뿌릴 값)
        String sqlSelect =
            "SELECT product_id, ingredient_id, product_name, description, price, unit_quantity " +
            "FROM products " +
            "WHERE product_id = ? AND seller_id = ?";

        pstmt = conn.prepareStatement(sqlSelect);
        pstmt.setInt(1, productId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();

        if (!rs.next()) {
%>
<script>
    alert('상품을 찾을 수 없거나 권한이 없습니다.');
    location.href = 'seller_products.jsp';
</script>
<%
            return;
        }

        ingredientId    = rs.getInt("ingredient_id");
        productNameVal  = rs.getString("product_name");
        descriptionVal  = rs.getString("description");
        priceVal        = rs.getInt("price");
        unitQtyVal      = rs.getBigDecimal("unit_quantity");

        if (productNameVal == null) productNameVal = "";
        if (descriptionVal == null) descriptionVal = "";
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>상품 정보 수정</title>
    <style>
        body {
            margin: 0;
            font-family: "Noto Sans KR", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
            background-color: #FAFAE2;
        }
        .seller-container {
            max-width: 720px;
            margin: 30px auto 40px auto;
            padding: 0 20px;
            box-sizing: border-box;
        }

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
        .seller-sub strong { font-weight: 700; }
        .link-text {
            font-size: 12px;
            color: #555;
            text-decoration: none;
        }
        .link-text:hover { text-decoration: underline; }

        .form-card {
            background-color: #FFFFFF;
            border-radius: 18px;
            box-shadow: 0 1px 4px rgba(0,0,0,0.12);
            padding: 18px 20px;
        }

        .form-row {
            margin-bottom: 12px;
        }
        .form-row label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 4px;
        }
        .form-row select,
        .form-row input[type="text"],
        .form-row input[type="number"],
        .form-row textarea {
            width: 100%;
            box-sizing: border-box;
            padding: 7px 9px;
            border-radius: 8px;
            border: 1px solid #ccc;
            font-size: 13px;
        }
        .form-row textarea {
            resize: vertical;
        }

        .form-actions {
            margin-top: 16px;
            display: flex;
            gap: 8px;
            justify-content: flex-end;
        }
        .btn-primary {
            padding: 7px 14px;
            border-radius: 18px;
            border: none;
            background: #D3F36B;
            cursor: pointer;
            font-size: 13px;
        }
        .btn-primary:hover {
            background: #c3e55b;
        }
        .btn-cancel {
            padding: 7px 14px;
            border-radius: 18px;
            border: none;
            background: #E0E0E0;
            cursor: pointer;
            font-size: 13px;
        }

        .msg {
            margin-top: 10px;
            padding: 8px 10px;
            border-radius: 10px;
            font-size: 13px;
        }
        .msg.err {
            background-color: #FFE0E0;
            border: 1px solid #CC0000;
            color: #802020;
        }
    </style>
</head>
<body>
<div class="seller-container">

    <div class="seller-header-card">
        <div class="seller-title">상품 정보 수정</div>
        <div class="seller-sub">
            <strong><%= userName %></strong> 님의 상품 (ID: <%= productId %>) 정보입니다.
        </div>
        <a href="seller_products.jsp" class="link-text">← 판매자 센터로 돌아가기</a>
    </div>

    <div class="form-card">
        <% if (error != null) { %>
            <div class="msg err"><%= error %></div>
        <% } %>

        <!-- ★ 수정 폼 -->
        <form method="post">
            <input type="hidden" name="product_id" value="<%= productId %>" />

            <div class="form-row">
                <label for="ingredient_id">재료 선택</label>
                <select name="ingredient_id" id="ingredient_id" required>
                    <option value="">-- 재료를 선택하세요 --</option>
                    <%
                        // 재료 목록 select (현재 선택된 재료는 selected)
                        PreparedStatement pstmt2 = null;
                        ResultSet rs2 = null;
                        try {
                            String sqlIng = "SELECT ingredient_id, name FROM ingredients ORDER BY name ASC";
                            pstmt2 = conn.prepareStatement(sqlIng);
                            rs2 = pstmt2.executeQuery();
                            while (rs2.next()) {
                                int ingId = rs2.getInt("ingredient_id");
                                String ingName = rs2.getString("name");
                    %>
                    <option value="<%= ingId %>" <%= (ingId == ingredientId ? "selected" : "") %>>
                        <%= ingName %>
                    </option>
                    <%
                            }
                        } finally {
                            if (rs2 != null) try { rs2.close(); } catch (Exception ignore) {}
                            if (pstmt2 != null) try { pstmt2.close(); } catch (Exception ignore) {}
                        }
                    %>
                </select>
            </div>

            <div class="form-row">
                <label for="product_name">상품명</label>
                <input type="text" name="product_name" id="product_name"
                       value="<%= productNameVal %>" required />
            </div>

            <div class="form-row">
                <label for="description">상품 설명</label>
                <textarea name="description" id="description" rows="4"><%= descriptionVal %></textarea>
            </div>

            <div class="form-row">
                <label for="price">가격(원)</label>
                <input type="number" name="price" id="price" min="0"
                       value="<%= priceVal %>" required />
            </div>

            <div class="form-row">
                <label for="unit_quantity">단위 수량</label>
                <input type="text" name="unit_quantity" id="unit_quantity"
                       value="<%= (unitQtyVal != null ? unitQtyVal.toPlainString() : "1.00") %>" required />
            </div>

            <div class="form-actions">
                <button type="button" class="btn-cancel" onclick="location.href='seller_products.jsp'">취소</button>
                <button type="submit" class="btn-primary">저장하기</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>
<%
    } catch (Exception e) {
        e.printStackTrace();
%>
<script>
    alert('상품 수정 페이지 로딩 중 오류가 발생했습니다.');
    history.back();
</script>
<%
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
