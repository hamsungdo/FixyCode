<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.security.MessageDigest" %>
<%! 
    // signup_process.jsp와 동일한 해시 함수 (복붙)
    public String sha256(String input) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] hash = md.digest(input.getBytes("UTF-8"));

        StringBuilder sb = new StringBuilder();
        for (byte b : hash) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String loginId = request.getParameter("login_id");
    String password = request.getParameter("password");

    if (loginId == null || loginId.trim().isEmpty() ||
        password == null || password.trim().isEmpty()) {
%>
        <script>
            alert('아이디와 비밀번호를 모두 입력해주세요.');
            history.back();
        </script>
<%
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        // 입력한 비밀번호를 SHA-256 해시로 변환
        String passwordHash = sha256(password);

        String url = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String sql = "SELECT user_id, login_id, name, role_id " +
                     "FROM users " +
                     "WHERE login_id = ? AND password_hash = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, loginId);
        pstmt.setString(2, passwordHash);

        rs = pstmt.executeQuery();

        if (rs.next()) {
            int userId  = rs.getInt("user_id");
            String name = rs.getString("name");
            int roleId  = rs.getInt("role_id");

            // 세션 저장
            session.setAttribute("user_id", userId);
            session.setAttribute("login_id", rs.getString("login_id"));
            session.setAttribute("user_name", name);
            session.setAttribute("role_id", roleId);

            // ★ 역할별로 이동할 URL 결정
            String redirectUrl;
            if (roleId == 2) {          // SELLER
                redirectUrl = "s/seller_products.jsp";   // 판매자 상품 관리 페이지
            } else if (roleId == 1) {   // ADMIN
                redirectUrl = "a/admin_index.jsp";        // (나중에 만들 관리자 메인)
            } else {                    // 일반 USER
                redirectUrl = "u/index.jsp";                  // 기존 유저 메인
            }
        %>
            <script>
                alert('로그인에 성공했습니다.');
                location.href = '<%= redirectUrl %>';
            </script>
        <%
        } else {
            // 로그인 실패...

        }

    } catch (Exception e) {
        e.printStackTrace();
%>
        <script>
            alert('로그인 처리 중 오류가 발생했습니다.');
            history.back();
        </script>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>
