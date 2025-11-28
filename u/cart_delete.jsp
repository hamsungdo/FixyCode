<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
    // 0. 한글 & 로그인 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 1. 파라미터에서 cart_item_id 받기
    String cartItemIdParam = request.getParameter("cart_item_id");
    int cartItemId = 0;

    try {
        if (cartItemIdParam != null) {
            cartItemId = Integer.parseInt(cartItemIdParam.trim());
        }
    } catch (NumberFormatException e) {
        response.sendRedirect("cart.jsp");
        return;
    }

    if (cartItemId <= 0) {
        response.sendRedirect("cart.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql =
            "DELETE FROM cart_items " +
            "WHERE cart_item_id = ? AND user_id = ?";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, cartItemId);
        pstmt.setInt(2, userId);
        pstmt.executeUpdate();

        // 삭제 후 다시 장바구니로 이동
        response.sendRedirect("cart.jsp");
        return;

    } catch (Exception e) {
        e.printStackTrace();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>장바구니 삭제 오류</title>
</head>
<body>
    <p>장바구니에서 상품을 삭제하는 중 오류가 발생했습니다.</p>
    <p><a href="cart.jsp">← 장바구니로 돌아가기</a></p>
</body>
</html>
<%
    } finally {
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn  != null) conn.close(); } catch (Exception ignore) {}
    }
%>
