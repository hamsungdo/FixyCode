<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.math.*" %>

<%
    // 1. 한글 처리 + 로그인 체크
    request.setCharacterEncoding("UTF-8");

    // 세션에서 로그인한 사용자 정보 가져오기
    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    // 로그인 안 되어 있으면 로그인 페이지로 이동
    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 2. qr_result.jsp에서 넘어온 파라미터 받기
    String ingParam  = request.getParameter("ingredient_id");
    String qtyParam  = request.getParameter("quantity");

    int ingredientId = 0;
    BigDecimal quantity = null;

    try {
        if (ingParam != null) {
            ingredientId = Integer.parseInt(ingParam.trim());
        }
    } catch (NumberFormatException e) {
        ingredientId = 0;
    }

    try {
        if (qtyParam != null) {
            quantity = new BigDecimal(qtyParam.trim());
        }
    } catch (Exception e) {
        quantity = null;
    }

    // 3. 값 검증 (재료 ID, 수량이 유효한지)
    if (ingredientId <= 0 || quantity == null || quantity.compareTo(BigDecimal.ZERO) <= 0) {
%>
        <script>
            alert("QR에서 가져온 재료 정보가 잘못되었습니다.\n다시 스캔해 주세요.");
            location.href = "qr_scan.jsp";
        </script>
<%
        return;
    }

    // 4. DB에 lots(냉장고 재고) INSERT
    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        /*
           lots 테이블 구조 (네가 만들어둔 것 기준):

           CREATE TABLE lots (
             lot_id        INT PRIMARY KEY AUTO_INCREMENT,
             user_id       INT NOT NULL,
             ingredient_id INT NOT NULL,
             quantity      DECIMAL(10,2) NOT NULL,
             received_date    DATE NOT NULL,
             expiry_date      DATE NULL,
             recommended_date DATE NULL,
             quality_code  TINYINT UNSIGNED NOT NULL DEFAULT 1,
             status_code   TINYINT UNSIGNED NOT NULL DEFAULT 1
           );
        */

        String sql =
            "INSERT INTO lots (" +
            "  user_id, ingredient_id, quantity, " +
            "  received_date, expiry_date, recommended_date, " +
            "  quality_code, status_code" +
            ") VALUES (" +
            "  ?, ?, ?, CURDATE(), NULL, NULL, 1, 1" +
            ")";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId);          // 현재 로그인한 사용자
        pstmt.setInt(2, ingredientId);    // QR에서 찾은 재료 ID
        pstmt.setBigDecimal(3, quantity); // QR에서 가져온 수량 (예: unit_quantity)

        int rows = pstmt.executeUpdate();

        if (rows > 0) {
            // 5. 성공 시: 알림 후 메인(냉장고) 페이지로 이동
%>
            <script>
                alert("냉장고에 재고가 추가되었습니다!");
                location.href = "index.jsp";   // or 'fridge.jsp' 원하는 곳으로
            </script>
<%
        } else {
%>
            <script>
                alert("재고 추가에 실패했습니다. 다시 시도해 주세요.");
                location.href = "qr_scan.jsp";
            </script>
<%
        }

    } catch (Exception e) {
        e.printStackTrace();
%>
        <script>
            alert("재고 추가 중 오류가 발생했습니다. 다시 시도해 주세요.");
            location.href = "qr_scan.jsp";
        </script>
<%
    } finally {
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn  != null) conn.close();  } catch (Exception ignore) {}
    }
%>
