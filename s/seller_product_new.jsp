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
    if (roleId != 2) { // SELLER만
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

        String method = request.getMethod();

        // ★ POST 요청이면 → INSERT 처리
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
                int ingredientId = Integer.parseInt(ingredientIdStr);
                int price        = Integer.parseInt(priceStr);
                java.math.BigDecimal unitQty = new java.math.BigDecimal(unitQtyStr);

                String sqlInsert =
                    "INSERT INTO products (seller_id, ingredient_id, product_name, description, price, unit_quantity, is_active) " +
                    "VALUES (?, ?, ?, ?, ?, ?, 1)";

                pstmt = conn.prepareStatement(sqlInsert);
                pstmt.setInt(1, userId);       // ★ 현재 로그인한 판매자
                pstmt.setInt(2, ingredientId);
                pstmt.setString(3, productName);
                pstmt.setString(4, description);
                pstmt.setInt(5, price);
                pstmt.setBigDecimal(6, unitQty);

                int inserted = pstmt.executeUpdate();

                if (inserted > 0) {
%>
<script>
    alert('새 상품이 등록되었습니다.');
    location.href = 'seller_products.jsp';
</script>
<%
                    return;
                } else {
                    error = "상품 등록에 실패했습니다.";
                }

                pstmt.close();
                pstmt = null;
            }
        }

        // ★ 재료 목록 조회 (select용)
        String sqlIng = "SELECT ingredient_id, name FROM ingredients ORDER BY name ASC";
        pstmt = conn.prepareStatement(sqlIng);
        rs = pstmt.executeQuery();

%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>새 상품 등록</title>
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
        <div class="seller-title">새 상품 등록</div>
        <div class="seller-sub">
            <strong><%= userName %></strong> 님, 판매하실 상품 정보를 입력해주세요.
        </div>
        <a href="seller_products.jsp" class="link-text">← 판매자 센터로 돌아가기</a>
    </div>

    <div class="form-card">
        <% if (error != null) { %>
            <div class="msg err"><%= error %></div>
        <% } %>

        <!-- ★ 상품 등록 폼 -->
        <form method="post">
            <div class="form-row">
                <label for="ingredient_id">재료 선택</label>
                <select name="ingredient_id" id="ingredient_id" required>
                    <option value="">-- 재료를 선택하세요 --</option>
                    <%
                        while (rs.next()) {
                            int ingId = rs.getInt("ingredient_id");
                            String ingName = rs.getString("name");
                    %>
                    <option value="<%= ingId %>"><%= ingName %></option>
                    <%
                        }
                    %>
                </select>
            </div>

            <div class="form-row">
                <label for="product_name">상품명</label>
                <input type="text" name="product_name" id="product_name" required />
            </div>

            <div class="form-row">
                <label for="description">상품 설명</label>
                <textarea name="description" id="description" rows="4" placeholder="옵션입니다."></textarea>
            </div>

            <div class="form-row">
                <label for="price">가격(원)</label>
                <input type="number" name="price" id="price" min="0" required />
            </div>

            <div class="form-row">
                <label for="unit_quantity">단위 수량 (예: 100.00)</label>
                <input type="text" name="unit_quantity" id="unit_quantity" value="1.00" required />
            </div>

            <div class="form-actions">
                <button type="button" class="btn-cancel" onclick="location.href='seller_products.jsp'">취소</button>
                <button type="submit" class="btn-primary">등록하기</button>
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
    alert('상품 등록 페이지 로딩 중 오류가 발생했습니다.');
    history.back();
</script>
<%
    } finally {
        if (rs != null)   try { rs.close(); }   catch (Exception ignore) {}
        if (pstmt != null)try { pstmt.close(); }catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
