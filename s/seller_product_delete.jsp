<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
    request.setCharacterEncoding("UTF-8");

    Integer userId = (Integer) session.getAttribute("user_id");
    Integer roleId = (Integer) session.getAttribute("role_id");

    if (userId == null || roleId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }
    if (roleId != 2) { // SELLER만
        response.sendRedirect("../u/index.jsp");
        return;
    }

    String productIdStr = request.getParameter("product_id");
    if (productIdStr == null || productIdStr.trim().isEmpty()) {
%>
<script>
    alert('삭제할 상품 ID가 없습니다.');
    location.href = 'seller_products.jsp';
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

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sqlDelete =
            "DELETE FROM products WHERE product_id = ? AND seller_id = ?";

        pstmt = conn.prepareStatement(sqlDelete);
        pstmt.setInt(1, productId);
        pstmt.setInt(2, userId);

        int deleted = pstmt.executeUpdate();

        if (deleted > 0) {
%>
<script>
    alert('상품이 삭제되었습니다.');
    location.href = 'seller_products.jsp';
</script>
<%
        } else {
%>
<script>
    alert('상품 삭제에 실패했습니다. (본인 상품이 아닐 수 있습니다.)');
    location.href = 'seller_products.jsp';
</script>
<%
        }

    } catch (Exception e) {
        e.printStackTrace();
%>
<script>
    alert('상품 삭제 처리 중 오류가 발생했습니다.');
    location.href = 'seller_products.jsp';
</script>
<%
    } finally {
        if (pstmt != null) try { pstmt.close(); } catch (Exception ignore) {}
        if (conn != null) try { conn.close(); } catch (Exception ignore) {}
    }
%>
