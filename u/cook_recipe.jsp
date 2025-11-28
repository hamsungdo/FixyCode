<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*, java.math.BigDecimal" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>레시피 조리 시작</title>
</head>
<body>
<%
    // 0. 한글 & 세션 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 1. recipe_id 파라미터 받기
    String recipeIdParam = request.getParameter("recipe_id");
    int recipeId = 0;
    try {
        if (recipeIdParam != null) {
            recipeId = Integer.parseInt(recipeIdParam);
        }
    } catch (NumberFormatException e) {
        recipeId = 0;
    }

    if (recipeId <= 0) {
%>
        <script>
            alert('잘못된 레시피 번호입니다.');
            location.href = 'recipe_list.jsp';
        </script>
<%
        return;
    }

    // 2. 레시피에 필요한 재료 정보를 담을 클래스
    class NeededItem {
        int ingredientId;
        String ingredientName;
        BigDecimal requiredQty; // 레시피에서 필요한 양
        String unit;
    }

    List<NeededItem> neededItems = new ArrayList<NeededItem>();
    List<NeededItem> insufficientItems = new ArrayList<NeededItem>(); // 부족한 재료 리스트

    Connection conn = null;
    PreparedStatement pstmtNeed  = null;
    PreparedStatement pstmtSum   = null;
    PreparedStatement pstmtLots  = null;
    PreparedStatement pstmtUpdate = null;
    ResultSet rsNeed  = null;
    ResultSet rsSum   = null;
    ResultSet rsLots  = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // 🔐 트랜잭션 시작
        conn.setAutoCommit(false);

        // 3. 이 레시피에 필요한 재료 목록 가져오기
        //    recipe_items + ingredients
        String sqlNeed =
            "SELECT ri.ingredient_id, i.name AS ingredient_name, " +
            "       ri.quantity, ri.unit " +
            "FROM recipe_items ri " +
            "JOIN ingredients i ON ri.ingredient_id = i.ingredient_id " +
            "WHERE ri.recipe_id = ?";

        pstmtNeed = conn.prepareStatement(sqlNeed);
        pstmtNeed.setInt(1, recipeId);
        rsNeed = pstmtNeed.executeQuery();

        while (rsNeed.next()) {
            NeededItem ni = new NeededItem();
            ni.ingredientId   = rsNeed.getInt("ingredient_id");
            ni.ingredientName = rsNeed.getString("ingredient_name");
            BigDecimal q = rsNeed.getBigDecimal("quantity");
            ni.requiredQty = (q != null ? q : BigDecimal.ZERO);
            ni.unit        = rsNeed.getString("unit");
            if (ni.ingredientName == null) ni.ingredientName = "";
            if (ni.unit == null) ni.unit = "";

            neededItems.add(ni);
        }

        if (neededItems.isEmpty()) {
            // 레시피에 재료가 하나도 없는 경우
            conn.rollback();
%>
            <script>
                alert('이 레시피에는 등록된 재료가 없어 조리량을 차감할 수 없습니다.');
                location.href = 'recipe_detail.jsp?recipe_id=<%= recipeId %>';
            </script>
<%
            return;
        }

        // 4. 각 재료별로 "내 냉장고에 충분한 양이 있는지" 먼저 확인
        String sqlSum =
            "SELECT SUM(quantity) AS total_qty " +
            "FROM lots " +
            "WHERE user_id = ? " +
            "  AND ingredient_id = ? " +
            "  AND status_code = 1 " +        // 보유중
            "  AND quantity > 0";

        pstmtSum = conn.prepareStatement(sqlSum);

        for (NeededItem ni : neededItems) {
            pstmtSum.setInt(1, userId);
            pstmtSum.setInt(2, ni.ingredientId);
            rsSum = pstmtSum.executeQuery();

            BigDecimal totalQty = BigDecimal.ZERO;
            if (rsSum.next() && rsSum.getBigDecimal("total_qty") != null) {
                totalQty = rsSum.getBigDecimal("total_qty");
            }

            // 필요량보다 적으면 부족한 재료 목록에 추가
            if (totalQty.compareTo(ni.requiredQty) < 0) {
                insufficientItems.add(ni);
            }

            if (rsSum != null) { rsSum.close(); rsSum = null; }
        }

        // 5. 하나라도 부족한 재료가 있으면 롤백 + 안내 후 종료
        if (!insufficientItems.isEmpty()) {
            conn.rollback();
%>
            <script>
                let msg = '다음 재료의 양이 부족해서 조리를 시작할 수 없습니다.\\n\\n';
<%
            for (NeededItem ni : insufficientItems) {
%>
                msg += '- <%= ni.ingredientName %> (필요: <%= ni.requiredQty.toPlainString() %><%= ni.unit %>)\\n';
<%
            }
%>
                alert(msg);
                history.back();
            </script>
<%
            return;
        }

        // 6. 이제 실제로 lots에서 재고 차감 (유통기한 빠른 순 / 받은 날짜 빠른 순)
        String sqlLots =
            "SELECT lot_id, quantity " +
            "FROM lots " +
            "WHERE user_id = ? " +
            "  AND ingredient_id = ? " +
            "  AND status_code = 1 " +
            "  AND quantity > 0 " +
            "ORDER BY " +
            "  (expiry_date IS NULL), expiry_date ASC, " +
            "  received_date ASC, lot_id ASC";

        pstmtLots = conn.prepareStatement(sqlLots);

        String sqlUpdate =
            "UPDATE lots " +
            "SET quantity = ?, status_code = ? " +
            "WHERE lot_id = ?";
        pstmtUpdate = conn.prepareStatement(sqlUpdate);

        for (NeededItem ni : neededItems) {
            // 이 재료에 대해 필요량만큼 여러 lot에서 차감
            BigDecimal remaining = ni.requiredQty;

            pstmtLots.setInt(1, userId);
            pstmtLots.setInt(2, ni.ingredientId);
            rsLots = pstmtLots.executeQuery();

            while (rsLots.next() && remaining.compareTo(BigDecimal.ZERO) > 0) {
                int lotId = rsLots.getInt("lot_id");
                BigDecimal lotQty = rsLots.getBigDecimal("quantity");
                if (lotQty == null) lotQty = BigDecimal.ZERO;

                // lotQty > remaining 이면 일부만 차감
                if (lotQty.compareTo(remaining) > 0) {
                    BigDecimal newQty = lotQty.subtract(remaining);

                    pstmtUpdate.setBigDecimal(1, newQty);
                    pstmtUpdate.setInt(2, 1);       // 아직 보유중
                    pstmtUpdate.setInt(3, lotId);
                    pstmtUpdate.executeUpdate();

                    remaining = BigDecimal.ZERO;
                } else {
                    // lotQty <= remaining 이면 이 로트는 전부 사용 (0으로 만들고 상태 = 소비완료)
                    pstmtUpdate.setBigDecimal(1, BigDecimal.ZERO);
                    pstmtUpdate.setInt(2, 2);       // 2 = 소비완료
                    pstmtUpdate.setInt(3, lotId);
                    pstmtUpdate.executeUpdate();

                    remaining = remaining.subtract(lotQty);
                }
            }

            if (rsLots != null) { rsLots.close(); rsLots = null; }

            // 방어적으로: remaining이 남아 있다면 뭔가 잘못된 것 → 롤백
            if (remaining.compareTo(BigDecimal.ZERO) > 0) {
                conn.rollback();
%>
                <script>
                    alert('재고 차감 중 오류가 발생했습니다. 다시 시도해주세요.');
                    history.back();
                </script>
<%
                return;
            }
        }

        // 7. 모든 재료 차감 성공 → 커밋
        conn.commit();
%>
        <script>
            alert('재료 차감이 완료되었습니다! 냉장고 재고가 업데이트되었습니다.');
            // 레시피 상세 페이지로 다시 이동
            location.href = 'recipe_detail.jsp?recipe_id=<%= recipeId %>';
        </script>
<%
    } catch (Exception e) {
        e.printStackTrace();
        if (conn != null) {
            try { conn.rollback(); } catch (Exception ignore) {}
        }
%>
        <script>
            alert('조리 시작 처리 중 오류가 발생했습니다.');
            history.back();
        </script>
<%
    } finally {
        try { if (rsLots != null) rsLots.close(); } catch (Exception ignore) {}
        try { if (pstmtLots != null) pstmtLots.close(); } catch (Exception ignore) {}
        try { if (pstmtUpdate != null) pstmtUpdate.close(); } catch (Exception ignore) {}
        try { if (rsSum != null) rsSum.close(); } catch (Exception ignore) {}
        try { if (pstmtSum != null) pstmtSum.close(); } catch (Exception ignore) {}
        try { if (rsNeed != null) rsNeed.close(); } catch (Exception ignore) {}
        try { if (pstmtNeed != null) pstmtNeed.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>
</body>
</html>
