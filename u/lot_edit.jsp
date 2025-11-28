<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.math.*" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String lotIdParam = request.getParameter("lot_id");
    int lotId = 0;

    try {
        lotId = Integer.parseInt(lotIdParam);
    } catch (Exception e) {
        lotId = 0;
    }

    if (lotId <= 0) {
%>
        <p style="color:red;">잘못된 접근입니다.</p>
        <a href="fridge.jsp">← 나의 재료로 돌아가기</a>
<%
        return;
    }

    String ingredientName = null;
    BigDecimal quantity = null;
    String unit = null;
    int statusCode = 0;

    String message = null;
    boolean isError = false;

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        String action = request.getParameter("action");

        /* ---------------------------
           (1) 소비완료 처리 (status_code = 2)
        ---------------------------- */
        if ("consume".equals(action)) {
            String sql =
                "UPDATE lots SET status_code = 2 WHERE lot_id = ? AND user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, lotId);
            pstmt.setInt(2, userId);
            int changed = pstmt.executeUpdate();
            pstmt.close();

            if (changed > 0) {
                message = "해당 재료가 '소비완료'로 처리되었습니다.";
                isError = false;
            } else {
                message = "재료를 찾을 수 없습니다.";
                isError = true;
            }
        }

        /* ---------------------------
           (2) 폐기 처리 (status_code = 3)
        ---------------------------- */
        if ("dispose".equals(action)) {
            String sql =
                "UPDATE lots SET status_code = 3 WHERE lot_id = ? AND user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, lotId);
            pstmt.setInt(2, userId);
            int changed = pstmt.executeUpdate();
            pstmt.close();

            if (changed > 0) {
                message = "해당 재료가 폐기되었습니다.";
                isError = false;
            } else {
                message = "재료를 찾을 수 없습니다.";
                isError = true;
            }
        }

        /* ---------------------------
           (3) 수량 수정 (기본 POST)
           - action 파라미터가 consume/ dispose 둘 다 아닐 때
        ---------------------------- */
        if ("POST".equalsIgnoreCase(request.getMethod())
            && action == null) {

            String qtyParam = request.getParameter("quantity");
            BigDecimal newQty = null;

            try {
                if (qtyParam != null && !qtyParam.trim().isEmpty()) {
                    newQty = new BigDecimal(qtyParam.trim());
                } else {
                    newQty = null;
                }
            } catch (Exception e) {
                newQty = null;
            }

            if (newQty == null || newQty.compareTo(BigDecimal.ZERO) < 0) {
                message = "수량은 0 이상 숫자로 입력해주세요.";
                isError = true;
            } else {
                String sqlUpdate =
                    "UPDATE lots SET quantity = ? WHERE lot_id = ? AND user_id = ?";
                pstmt = conn.prepareStatement(sqlUpdate);
                pstmt.setBigDecimal(1, newQty);
                pstmt.setInt(2, lotId);
                pstmt.setInt(3, userId);
                int updated = pstmt.executeUpdate();
                pstmt.close();

                if (updated > 0) {
                    message = "수량이 수정되었습니다.";
                    isError = false;
                } else {
                    message = "재료 정보를 찾을 수 없습니다.";
                    isError = true;
                }
            }
        }

        /* ---------------------------
           (4) 최신 상태 조회
        ---------------------------- */
        String sql =
            "SELECT i.name, l.quantity, i.default_unit, l.status_code " +
            "FROM lots l JOIN ingredients i ON l.ingredient_id = i.ingredient_id " +
            "WHERE l.lot_id = ? AND l.user_id = ?";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, lotId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();

        if (rs.next()) {
            ingredientName = rs.getString("name");
            quantity       = rs.getBigDecimal("quantity");
            unit           = rs.getString("default_unit");
            statusCode     = rs.getInt("status_code");
        } else {
            message = "재료가 존재하지 않습니다.";
            isError = true;
        }

    } catch (Exception e) {
        e.printStackTrace();
        message = "오류가 발생했습니다.";
        isError = true;
    } finally {
        try { if (rs != null) rs.close(); } catch(Exception ignore){}
        try { if (pstmt != null) pstmt.close(); } catch(Exception ignore){}
        try { if (conn != null) conn.close(); } catch(Exception ignore){}
    }

    if (ingredientName == null) ingredientName = "알 수 없음";
    if (quantity == null)       quantity = BigDecimal.ZERO;
    if (unit == null)           unit = "";
%>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>재료 수정</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<style>
body {
    margin: 0;
    font-family: "Noto Sans KR", sans-serif;
    background-color: #FAFAE2;
}
.container {
    width: 393px;
    margin: 0 auto;
    min-height: 100vh;
    padding-bottom: 80px;
    box-sizing: border-box;
}
.topnav {
    position: fixed;
    top: 0;
    left: 50%;
    transform: translateX(-50%);
    width: 393px;
    background: #fff;
    padding: 6px 20px;
    z-index: 1000;
    box-shadow: 0 1px 4px rgba(0,0,0,0.1);
}
.topnav .top {
    display: grid;
    grid-template-columns: 40px 1fr 40px;
    align-items: center;
    height: 39px;
}
.page-wrapper {
    padding: 80px 16px 0;
    box-sizing: border-box;
}
.edit-card {
    background: #fff;
    padding: 16px;
    border-radius: 16px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.2);
}
.edit-title {
    font-size: 18px;
    font-weight: 600;
    margin-bottom: 6px;
}
.edit-sub {
    font-size: 13px;
    color: #555;
    margin-bottom: 10px;
}
.form-row {
    margin-top: 12px;
}
.form-row label {
    font-size: 13px;
    display: block;
    margin-bottom: 4px;
}
.form-row input[type="number"] {
    width: 100%;
    height: 36px;
    border-radius: 10px;
    border: 1px solid #ccc;
    padding: 0 10px;
    box-sizing: border-box;
}
.primary-btn {
    width: 100%;
    height: 38px;
    border-radius: 999px;
    border: none;
    background: #D3F36B;
    margin-top: 10px;
    font-weight: 600;
    cursor: pointer;
}
.dispose-btn {
    width: 100%;
    height: 36px;
    border-radius: 999px;
    border: none;
    background: #ff6b6b;
    margin-top: 8px;
    font-weight: 600;
    color: #fff;
    cursor: pointer;
}
.consume-btn {
    width: 100%;
    height: 36px;
    border-radius: 999px;
    border: none;
    background: #74b9ff;
    margin-top: 8px;
    font-weight: 600;
    color: #fff;
    cursor: pointer;
}
.message {
    margin-top: 10px;
    font-size: 13px;
}
.status-tag {
    display: inline-block;
    padding: 3px 8px;
    border-radius: 10px;
    font-size: 11px;
    margin-bottom: 8px;
}
.status-1 { background:#D3F36B; }
.status-2 { background:#74b9ff; color:#fff; }
.status-3 { background:#ff7675; color:#fff; }
.back-link {
    margin-top: 12px;
    font-size: 13px;
}
.back-link a {
    color: #333;
    text-decoration: none;
}
</style>
</head>
<body>

<div class="container">
    <div class="topnav">
        <nav class="top">
            <div onclick="history.back()" style="cursor:pointer;">←</div>
            <div style="text-align:center; font-size:15px;">재료 관리</div>
            <div></div>
        </nav>
    </div>

    <div class="page-wrapper">
        <div class="edit-card">
            <%
                String statusText = "";
                String statusClass = "";
                if (statusCode == 1) { statusText="보유중"; statusClass="status-1"; }
                else if (statusCode == 2) { statusText="소비완료"; statusClass="status-2"; }
                else if (statusCode == 3) { statusText="폐기됨"; statusClass="status-3"; }
            %>

            <span class="status-tag <%= statusClass %>"><%= statusText %></span>

            <div class="edit-title"><%= ingredientName %></div>
            <div class="edit-sub">
                현재 수량:
                <strong><%= quantity.toPlainString() %> <%= unit %></strong>
            </div>

            <% if (statusCode == 1) { %>
            <!-- ✔ 보유중일 때만 수정/소비/폐기 가능 -->
            <form method="post" action="lot_edit.jsp">
                <input type="hidden" name="lot_id" value="<%= lotId %>">

                <div class="form-row">
                    <label>새 수량</label>
                    <input type="number" name="quantity" step="0.01"
                           value="<%= quantity.toPlainString() %>">
                </div>

                <button type="submit" class="primary-btn">수량 수정</button>
            </form>

            <form method="post" action="lot_edit.jsp"
                  onsubmit="return confirm('이 재료를 모두 사용하셨나요? 소비완료로 처리합니다.');">
                <input type="hidden" name="lot_id" value="<%= lotId %>">
                <input type="hidden" name="action" value="consume">
                <button type="submit" class="consume-btn">소비완료 처리</button>
            </form>

            <form method="post" action="lot_edit.jsp"
                  onsubmit="return confirm('정말 이 재료를 폐기하시겠습니까?');">
                <input type="hidden" name="lot_id" value="<%= lotId %>">
                <input type="hidden" name="action" value="dispose">
                <button type="submit" class="dispose-btn">폐기하기</button>
            </form>

            <% } else { %>
            <!-- ✔ 이미 소비완료 / 폐기된 재료 -->
            <p style="font-size:13px; color:#666; margin-top:6px;">
                이미 처리된 재료입니다. (수정/소비/폐기 불가)
            </p>
            <% } %>

            <% if (message != null) { %>
                <p class="message" style="color:<%= isError ? "red" : "green" %>;">
                    <%= message %>
                </p>
            <% } %>

            <div class="back-link">
                <a href="fridge.jsp">← 나의 재료로 돌아가기</a>
            </div>
        </div>
    </div>
</div>

</body>
</html>
