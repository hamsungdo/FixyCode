<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. 세션에서 로그인 정보 확인
    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 2. 파라미터 받기
    String productIdParam = request.getParameter("product_id");
    String qtyParam       = request.getParameter("quantity");

    int productId = 0;
    int qty       = 1;

    try {
        if (productIdParam != null) {
            productId = Integer.parseInt(productIdParam);
        }
    } catch (NumberFormatException ignore) {}

    try {
        if (qtyParam != null) {
            qty = Integer.parseInt(qtyParam);
        }
    } catch (NumberFormatException ignore) {}

    if (productId <= 0 || qty <= 0) {
        out.println("<script>alert('잘못된 요청입니다.'); location.href='product_list.jsp';</script>");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // 3. 이미 장바구니에 있는지 확인
        String sqlSelect =
            "SELECT quantity FROM cart_items WHERE user_id = ? AND product_id = ?";
        pstmt = conn.prepareStatement(sqlSelect);
        pstmt.setInt(1, userId);
        pstmt.setInt(2, productId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            // 이미 있다면 수량만 증가
            int currentQty = rs.getInt("quantity");
            rs.close();
            pstmt.close();

            String sqlUpdate =
                "UPDATE cart_items SET quantity = ? WHERE user_id = ? AND product_id = ?";
            pstmt = conn.prepareStatement(sqlUpdate);
            pstmt.setInt(1, currentQty + qty);
            pstmt.setInt(2, userId);
            pstmt.setInt(3, productId);
            pstmt.executeUpdate();
        } else {
            // 없으면 새로 INSERT
            rs.close();
            pstmt.close();

            String sqlInsert =
                "INSERT INTO cart_items (user_id, product_id, quantity) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(sqlInsert);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, productId);
            pstmt.setInt(3, qty);
            pstmt.executeUpdate();
        }

        // 4. 장바구니 페이지로 이동
        out.println("<script>alert('장바구니에 담았습니다.'); location.href='cart.jsp';</script>");

    } catch (Exception e) {
        e.printStackTrace();
        out.println("<script>alert('장바구니 처리 중 오류가 발생했습니다.'); location.href='product_list.jsp';</script>");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>
