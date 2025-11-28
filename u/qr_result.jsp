<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.math.*" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. QR에서 넘어온 code 값 받기
    String code = request.getParameter("code");

    // 디버깅용으로 잠깐 찍어보기 (나중에 지워도 됨)
    // out.println("<p>DEBUG code = [" + code + "]</p>");

    int productId = 0;
    if (code != null && !code.trim().isEmpty()) {
        try {
            productId = Integer.parseInt(code.trim());
        } catch (NumberFormatException e) {
            productId = 0;
        }
    }

    String productName    = null;
    int ingredientId      = 0;
    String unit           = "";
    BigDecimal unitQuantity = null;

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        if (productId > 0) {
            String sql =
                "SELECT p.product_id, p.product_name, p.unit_quantity, " +
                "       i.ingredient_id, i.default_unit " +
                "FROM products p " +
                "JOIN ingredients i ON p.ingredient_id = i.ingredient_id " +
                "WHERE p.product_id = ?";

            pstmt = conn.prepareStatement(sql);

            // ⭐ 여기서 문자열이 아닌, 숫자 형태로 바인딩!
            pstmt.setInt(1, productId);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                productName   = rs.getString("product_name");
                ingredientId  = rs.getInt("ingredient_id");
                unit          = rs.getString("default_unit");
                unitQuantity  = rs.getBigDecimal("unit_quantity");
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }

    if (unit == null) unit = "";
    if (unitQuantity == null) unitQuantity = BigDecimal.ONE;
%>

<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>QR 결과</title></head>
<body>

<% if (productName == null) { %>
    <p>알 수 없는 QR 코드입니다: <%= (code != null ? code : "null") %></p>
    <p>해당 ID(<%= productId %>)로 상품을 찾을 수 없습니다.</p>
    <p><a href="qr_scan.jsp">다시 스캔하기</a></p>
<% } else { %>

<h2>스캔된 상품</h2>
<p><strong><%= productName %></strong></p>
<p>재료 단위: <%= unitQuantity.toPlainString() %> <%= unit %></p>

<form method="post" action="qr_add_lot.jsp">
    <input type="hidden" name="ingredient_id" value="<%= ingredientId %>">
    <input type="hidden" name="quantity" value="<%= unitQuantity.toPlainString() %>">
    <button type="submit">냉장고에 추가하기</button>
</form>

<% } %>

</body>
</html>
