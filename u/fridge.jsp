<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
    request.setCharacterEncoding("UTF-8");

    Integer userId = (Integer) session.getAttribute("user_id");
    String userName = (String) session.getAttribute("user_name");
    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    String storage = request.getParameter("storage");
    if (storage == null || storage.trim().isEmpty()) {
        storage = "FRIDGE";
    }

    String storageLabel = "냉장";
    if ("ROOM".equalsIgnoreCase(storage))       storageLabel = "실온";
    else if ("FREEZE".equalsIgnoreCase(storage)) storageLabel = "냉동";
    else if ("ALL".equalsIgnoreCase(storage))    storageLabel = "전체";

    String storageCodeFilter = null;   // 1=실온, 2=냉장, 3=냉동
    if ("ROOM".equalsIgnoreCase(storage))   storageCodeFilter = "1";
    else if ("FRIDGE".equalsIgnoreCase(storage)) storageCodeFilter = "2";
    else if ("FREEZE".equalsIgnoreCase(storage)) storageCodeFilter = "3";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    class StockItem {
        int lotId;
        String name;
        String quantity;
        String unit;
        String storageCode;
    }

    List<StockItem> items = new ArrayList<StockItem>();

    try {
        String url = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        conn = DriverManager.getConnection(url, "root", "root");

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT l.lot_id, i.name, l.quantity, i.default_unit, i.storage_code ");
        sql.append("FROM lots l JOIN ingredients i ON l.ingredient_id = i.ingredient_id ");
        sql.append("WHERE l.user_id = ? AND l.status_code = 1 "); // ✔ 보유중인 것만

        boolean hasFilter = false;
        if (storageCodeFilter != null) {
            sql.append("AND i.storage_code = ? ");
            hasFilter = true;
        }
        sql.append("ORDER BY i.name ASC ");

        pstmt = conn.prepareStatement(sql.toString());
        int idx = 1;
        pstmt.setInt(idx++, userId);
        if (hasFilter) {
            pstmt.setString(idx++, storageCodeFilter);
        }

        rs = pstmt.executeQuery();
        while (rs.next()) {
            StockItem s = new StockItem();
            s.lotId       = rs.getInt("lot_id");
            s.name        = rs.getString("name");
            s.quantity    = rs.getBigDecimal("quantity").toPlainString();
            s.unit        = rs.getString("default_unit");
            s.storageCode = rs.getString("storage_code");
            if (s.unit == null) s.unit = "";
            items.add(s);
        }

    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch(Exception ignore){}
        try { if (pstmt != null) pstmt.close(); } catch(Exception ignore){}
        try { if (conn != null) conn.close(); } catch(Exception ignore){}
    }
%>

<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<title>FIXY - 나의 재료</title>
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<style>
body {
    margin: 0;
    font-family: "Noto Sans KR";
    background-color: #FAFAE2;
}
.contaioner {
    width: 393px;
    margin-left: auto;
    margin-right: auto;
    background-color: #FAFAE2;
    min-height: 100vh;
    position: relative;
    padding-bottom: 80px;
    box-sizing: border-box;
}
.contaioner .topnav {
    position: fixed;
    top: 0;
    left: 50%;
    transform: translateX(-50%);
    width: 393px;
    box-sizing: border-box;
    background: #fff;
    padding: 6px 19px 6px 20px;
    z-index: 1000;
    box-shadow: 0 1px 4px rgba(0,0,0,0.08);
}
.topnav .top {
    display: grid;
    grid-template-columns: 40px 1fr 40px;
    align-items: center;
    height: 39px;
}
.text {
    text-align: center;
    font-size: 16px;
    font-weight: 300;
}
.right {
    display:flex;
    justify-content:flex-end;
}

/* midnav */
.contaioner .midnav {
    position: relative;
    top: 80px;
    left: 20px;
    width: 353px;
    height: 29px;
    display: flex;
    align-items: center;
    font-size: 20px;
    font-weight: 500;
}

/* 하단 네비 */
.contaioner .bottom-nav {
    background-color: #FFFFFF;
    position: fixed;
    left: 50%;
    transform: translateX(-50%);
    bottom: 0;
    width: 393px;
    height: 65px;
    border-top-right-radius: 30px;
    border-top-left-radius: 30px;
    display: flex;
    padding-top: 4px;
    padding-right: 31px;
    padding-left: 32px;
    justify-content: center;
    box-shadow: 0 -2px 5px 0 rgba(0, 0, 0, 0.25);
    box-sizing: border-box;
}
.contaioner .bottom-nav .bottom {
    display: flex;
    align-items: center;
    height: 58px;
    gap: 18px;
}

/* 재고 + 필터 영역 */
.item-grid {
    display: flex;
    flex-wrap: wrap;
    padding: 120px 16px 90px;
    box-sizing: border-box;
    gap: 10px;
}

/* 필터 버튼 줄 */
.filter-row {
    flex-basis: 100%;
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    margin-bottom: 8px;
}
.filter-pill {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    padding: 4px 10px;
    border-radius: 999px;
    background: #FFFFFF;
    border: 1px solid #DDDDDD;
    font-size: 12px;
    text-decoration: none;
    color: #333333;
}
.filter-pill.active {
    background: #D3F36B;
    border-color: #B0CF4A;
    font-weight: 600;
}

.empty-text {
    flex-basis: 100%;
    font-size: 13px;
    margin-top: 4px;
}

.item-card {
    width: 150px;
    min-height: 120px;
    background: #FFFFFF;
    border-radius: 10px;
    padding: 10px;
    font-size: 13px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.15);
    display: flex;
    flex-direction: column;
    justify-content: space-between;
}
.item-emoji {
    font-size: 24px;
}
.item-name {
    font-weight: 600;
    margin-top: 4px;
}
.item-qty {
    margin-top: 2px;
    font-size: 12px;
}
.manage-btn {
    margin-top: 6px;
    width: 100%;
    height: 28px;
    border-radius: 999px;
    border: none;
    background: #D3F36B;
    font-size: 12px;
    font-weight: 600;
    cursor: pointer;
}
</style>
</head>

<body>
<div class="contaioner">
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <img src="../images/topnav/back.svg" alt="뒤로가기"
                     onclick="history.back()" style="cursor:pointer;"/>
            </div>
            <div class="text">나의 재료</div>
            <div class="right">
                <a href="index.jsp"><img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/></a>
            </div>
        </nav>
    </div>
    
    <div class="midnav">
        <%= storageLabel %> 보관 식품
    </div>

    <!-- 재고 + 필터 -->
    <div class="item-grid">

        <!-- 필터 버튼 -->
        <div class="filter-row">
            <a href="fridge.jsp?storage=ALL"
               class="filter-pill <%= "ALL".equalsIgnoreCase(storage) ? "active" : "" %>">
                🍽 전체
            </a>
            <a href="fridge.jsp?storage=FRIDGE"
               class="filter-pill <%= "FRIDGE".equalsIgnoreCase(storage) ? "active" : "" %>">
                🥛 냉장
            </a>
            <a href="fridge.jsp?storage=ROOM"
               class="filter-pill <%= "ROOM".equalsIgnoreCase(storage) ? "active" : "" %>">
                🧅 실온
            </a>
            <a href="fridge.jsp?storage=FREEZE"
               class="filter-pill <%= "FREEZE".equalsIgnoreCase(storage) ? "active" : "" %>">
                ❄️ 냉동
            </a>
        </div>

        <!-- 재고 카드들 -->
        <%
            if (items.isEmpty()) {
        %>
            <p class="empty-text">해당 조건에 맞는 재고가 없습니다.</p>
        <%
            } else {
                for (StockItem it : items) {
                    String emoji = "🥛";
                    if ("1".equals(it.storageCode))      emoji = "🧅"; // 실온
                    else if ("2".equals(it.storageCode)) emoji = "🥫"; // 냉장
                    else if ("3".equals(it.storageCode)) emoji = "❄️"; // 냉동
        %>
            <div class="item-card">
                <div>
                    <div class="item-emoji"><%= emoji %></div>
                    <div class="item-name"><%= it.name %></div>
                    <div class="item-qty">
                        수량: <%= it.quantity %><%= it.unit %>
                    </div>
                </div>
                <form method="get" action="lot_edit.jsp">
                    <input type="hidden" name="lot_id" value="<%= it.lotId %>">
                    <button type="submit" class="manage-btn">수정 / 소비 / 폐기</button>
                </form>
            </div>
        <%
                }
            }
        %>
    </div>
    
    <div class="bottom-nav">
        <nav class="bottom">
            <a href="index.jsp"><img src="../images/bottomnav/homeSelected.svg" alt=""/></a>
            <a href="recipe_list.jsp"><img src="../images/bottomnav/recipe.svg" alt=""/></a>
            <a href="product_list.jsp"><img src="../images/bottomnav/buy.svg" alt=""/></a>
            <a href="story.html"><img src="../images/bottomnav/story.svg" alt=""/></a>
        </nav>
    </div>
</div>
</body>
</html>
