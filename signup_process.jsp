<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.security.MessageDigest" %>
<%! 
    // 비밀번호를 SHA-256으로 해시하는 메서드 (JSP 전역 선언)
    public String sha256(String input) throws Exception {
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] hash = md.digest(input.getBytes("UTF-8"));

        StringBuilder sb = new StringBuilder();
        for (byte b : hash) {
            sb.append(String.format("%02x", b)); // 2자리 16진수로 변환
        }
        return sb.toString();
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String loginId = request.getParameter("login_id");
    String password = request.getParameter("password");
    String name = request.getParameter("name");
    String roleIdStr = request.getParameter("role_id");

    int roleId = 3; // 기본값: 일반 사용자
    if (roleIdStr != null && !roleIdStr.isEmpty()) {
        try {
            roleId = Integer.parseInt(roleIdStr);
        } catch (NumberFormatException e) {
            roleId = 3;
        }
    }

    // 간단한 입력값 체크 (필요하면 더 추가 가능)
    if (loginId == null || loginId.trim().isEmpty() ||
        password == null || password.trim().isEmpty() ||
        name == null || name.trim().isEmpty()) {
%>
        <script>
            alert('모든 필드를 채워주세요.');
            history.back();
        </script>
<%
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;

    try {
        // 비밀번호 해시 생성
        String passwordHash = sha256(password);

        // DB 접속 정보 (네 환경에 맞게 수정!)
        String url = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // login_id는 UNIQUE라서 중복 시 에러가 날 수 있음
        String sql = "INSERT INTO users (login_id, password_hash, name, role_id) VALUES (?, ?, ?, ?)";
        pstmt = conn.prepareStatement(sql);
        pstmt.setString(1, loginId);
        pstmt.setString(2, passwordHash);
        pstmt.setString(3, name);
        pstmt.setInt(4, roleId);

        int row = pstmt.executeUpdate();

        if (row > 0) {
%>
            <script>
                alert('회원가입이 완료되었습니다. 로그인 페이지로 이동합니다.');
                location.href = 'login.jsp';
            </script>
<%
        } else {
%>
            <script>
                alert('회원가입에 실패했습니다. 다시 시도해주세요.');
                history.back();
            </script>
<%
        }

    } catch (SQLIntegrityConstraintViolationException e) {
        // login_id UNIQUE 제약조건 위반 시 (아이디 중복)
%>
        <script>
            alert('이미 사용 중인 아이디입니다. 다른 아이디를 사용해주세요.');
            history.back();
        </script>
<%
    } catch (Exception e) {
        // 임시: 에러 내용을 화면에 찍어보기
        out.println("<p style='color:red;'>오류 메시지: " + e.getMessage() + "</p>");
        e.printStackTrace(); // 콘솔에도 찍히게

        // 주석 처리해두자 (잠깐만 에러 확인용)
        // <script> alert('로그인 처리 중 오류가 발생했습니다.'); history.back(); </script>
    } finally {

        try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>
