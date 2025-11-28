<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
    // 0. 한글 & 로그인 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        // 로그인 안 되어 있으면 로그인 페이지로
        response.sendRedirect("../login.jsp");
        return;
    }

    // 1. 파라미터 받기 (어떤 장바구니 항목인지 + 새 수량)
    String cartItemIdParam = request.getParameter("cart_item_id");
    String quantityParam   = request.getParameter("quantity");

    int cartItemId = 0;
    int quantity   = 0;

    try {
        if (cartItemIdParam != null) {
            cartItemId = Integer.parseInt(cartItemIdParam.trim());
        }
        if (quantityParam != null) {
            quantity = Integer.parseInt(quantityParam.trim());
        }
    } catch (NumberFormatException e) {
        // 숫자 파싱 실패 시, 그냥 장바구니로 돌려보내기
        response.sendRedirect("cart.jsp");
        return;
    }

    // cart_item_id가 이상하면 바로 리턴
    if (cartItemId <= 0) {
        response.sendRedirect("cart.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmtUpdate = null;
    PreparedStatement pstmtDelete = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // 수량이 0 이하라면 → 삭제 처리
        if (quantity <= 0) {
            String sqlDelete =
                "DELETE FROM cart_items " +
                "WHERE cart_item_id = ? AND user_id = ?";

            pstmtDelete = conn.prepareStatement(sqlDelete);
            pstmtDelete.setInt(1, cartItemId);
            pstmtDelete.setInt(2, userId);
            pstmtDelete.executeUpdate();

        } else {
            // 2. 수량 UPDATE
            String sqlUpdate =
                "UPDATE cart_items " +
                "SET quantity = ? " +
                "WHERE cart_item_id = ? AND user_id = ?";

            pstmtUpdate = conn.prepareStatement(sqlUpdate);
            pstmtUpdate.setInt(1, quantity);
            pstmtUpdate.setInt(2, cartItemId);
            pstmtUpdate.setInt(3, userId);
            pstmtUpdate.executeUpdate();
        }

        // 처리 후 장바구니 화면으로 돌아가기
        response.sendRedirect("cart.jsp");
        return;

    } catch (Exception e) {
        e.printStackTrace();
%>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>장바구니 수량 수정 오류</title>
</head>
<body>
    <p>장바구니 수량을 수정하는 중 오류가 발생했습니다.</p>
    <p><a href="cart.jsp">← 장바구니로 돌아가기</a></p>
</body>
</html>
<%
    } finally {
        try { if (pstmtUpdate != null) pstmtUpdate.close(); } catch (Exception ignore) {}
        try { if (pstmtDelete != null) pstmtDelete.close(); } catch (Exception ignore) {}
        try { if (conn        != null) conn.close(); }      catch (Exception ignore) {}
    }
%>
