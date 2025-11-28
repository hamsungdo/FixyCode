<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
    // ★ 0. 한글 & 세션 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId = (Integer) session.getAttribute("user_id");
    String userName = (String) session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // ★ 1. 검색어 파라미터 (q)
    String q = request.getParameter("q");
    if (q == null) q = "";
    String qLike = "%" + q.trim() + "%";

    // ★ 2. 메인에서 넘어온 소진 임박 재료 ID들 (?near_ing_ids=1,3,5)
    String nearParam = request.getParameter("near_ing_ids");
    List<Integer> nearIngredientIds = new ArrayList<Integer>();

    if (nearParam != null && !nearParam.trim().isEmpty()) {
        String[] parts = nearParam.split(",");
        for (String s : parts) {
            s = s.trim();
            if (s.isEmpty()) continue;
            try {
                nearIngredientIds.add(Integer.parseInt(s));
            } catch (NumberFormatException ignore) {}
        }
    }

    // ★ 3. 레시피 정보를 담을 간단한 클래스
    class Recipe {
        int recipeId;
        String title;
        String description;
        String authorName;
        boolean usesNearIngredient;
    }

    List<Recipe> myRecipes = new ArrayList<Recipe>();
    List<Recipe> otherRecipes = new ArrayList<Recipe>();

    Connection conn = null;
    PreparedStatement pstmtMy = null;
    PreparedStatement pstmtOther = null;
    PreparedStatement pstmtNear = null;
    ResultSet rsMy = null;
    ResultSet rsOther = null;
    ResultSet rsNear = null;

    try {
        String url = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // ============================
        // ★ 4. 내가 등록한 레시피
        //     recipes: recipe_id, author_id, title, description
        // ============================
        String sqlMy =
            "SELECT r.recipe_id, r.title, r.description " +
            "FROM recipes r " +
            "WHERE r.author_id = ? " +      // 내 user_id가 author_id인 레시피
            "  AND r.title LIKE ? " +
            "ORDER BY r.title ASC";

        pstmtMy = conn.prepareStatement(sqlMy);
        pstmtMy.setInt(1, userId);
        pstmtMy.setString(2, qLike);
        rsMy = pstmtMy.executeQuery();

        while (rsMy.next()) {
            Recipe r = new Recipe();
            r.recipeId = rsMy.getInt("recipe_id");
            r.title = rsMy.getString("title");
            r.description = rsMy.getString("description");
            r.authorName = userName;
            r.usesNearIngredient = false; // 내 레시피는 일단 표시 안 함
            myRecipes.add(r);
        }

        // ============================
        // ★ 5. 일반 레시피(다른 사람 레시피)
        //     users: user_id, name
        // ============================
        String sqlOther =
            "SELECT r.recipe_id, r.title, r.description, u.name AS user_name " +
            "FROM recipes r " +
            "JOIN users u ON r.author_id = u.user_id " +
            "WHERE r.author_id <> ? " +      // 내가 아닌 사람
            "  AND r.title LIKE ? " +
            "ORDER BY r.title ASC";

        pstmtOther = conn.prepareStatement(sqlOther);
        pstmtOther.setInt(1, userId);
        pstmtOther.setString(2, qLike);
        rsOther = pstmtOther.executeQuery();

        while (rsOther.next()) {
            Recipe r = new Recipe();
            r.recipeId = rsOther.getInt("recipe_id");
            r.title = rsOther.getString("title");
            r.description = rsOther.getString("description");
            r.authorName = rsOther.getString("user_name");
            r.usesNearIngredient = false;  // 기본값
            otherRecipes.add(r);
        }

        // ============================
        // ★ 6. 소진 임박 재료를 사용하는 레시피 찾기
        //     recipe_items: recipe_id, ingredient_id
        // ============================
        Set<Integer> nearRecipeIds = new HashSet<Integer>();

        if (!nearIngredientIds.isEmpty()) {
            // IN (?, ?, ?) 동적으로 만들기
            StringBuilder sb = new StringBuilder();
            sb.append("SELECT DISTINCT recipe_id FROM recipe_items WHERE ingredient_id IN (");
            for (int i = 0; i < nearIngredientIds.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append("?");
            }
            sb.append(")");

            pstmtNear = conn.prepareStatement(sb.toString());
            int idx = 1;
            for (Integer ingId : nearIngredientIds) {
                pstmtNear.setInt(idx++, ingId);
            }

            rsNear = pstmtNear.executeQuery();
            while (rsNear.next()) {
                nearRecipeIds.add(rsNear.getInt("recipe_id"));
            }
        }

        // ★ 7. otherRecipes에 소진임박 재료 사용 여부 표시
        for (Recipe r : otherRecipes) {
            r.usesNearIngredient = nearRecipeIds.contains(r.recipeId);
        }

        // ★ 8. 소진임박 재료 사용 레시피를 앞으로 정렬
        if (!nearRecipeIds.isEmpty()) {
            Collections.sort(otherRecipes, new Comparator<Recipe>() {
                @Override
                public int compare(Recipe a, Recipe b) {
                    if (a.usesNearIngredient == b.usesNearIngredient) {
                        return a.title.compareTo(b.title); // 둘 다 같으면 제목순
                    }
                    if (a.usesNearIngredient && !b.usesNearIngredient) {
                        return -1;
                    }
                    if (!a.usesNearIngredient && b.usesNearIngredient) {
                        return 1;
                    }
                    return 0;
                }
            });
        }

    } catch (Exception e) {
        e.printStackTrace(); // 콘솔에서 에러 확인
    } finally {
        try { if (rsMy != null) rsMy.close(); } catch (Exception ignore) {}
        try { if (pstmtMy != null) pstmtMy.close(); } catch (Exception ignore) {}
        try { if (rsOther != null) rsOther.close(); } catch (Exception ignore) {}
        try { if (pstmtOther != null) pstmtOther.close(); } catch (Exception ignore) {}
        try { if (rsNear != null) rsNear.close(); } catch (Exception ignore) {}
        try { if (pstmtNear != null) pstmtNear.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>레시피 조회</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
    body {
        margin: 0;
        font-family: "Noto Sans KR", system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
        background-color: #FAFAE2;
    }

    .contaioner {
        width: 393px;
        margin-left: auto;
        margin-right: auto;
        background-color: #FAFAE2;
        min-height: 100vh;
        position: relative;
        padding-bottom: 80px; /* 하단 네비 공간 */
        box-sizing: border-box;
    }

    /* 상단 네비 */
    .topnav {
        position: fixed;
        top: 0;
        left: 50%;
        transform: translateX(-50%);
        width: 393px;
        box-sizing: border-box;
        background-color: #FFFFFF;
        padding: 8px 20px;
        z-index: 1000;
        box-shadow: 0 1px 4px rgba(0,0,0,0.08);
    }

    .top {
        display: grid;
        grid-template-columns: 40px 1fr 40px;
        align-items: center;
        height: 40px;
    }

    .top .text {
        text-align: center;
        font-size: 17px;
        font-weight: 500;
    }

    .top .left img,
    .top .right img {
        display: block;
    }

    /* 하단 네비 */
    .bottom-nav {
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
        z-index: 999;
    }

    .bottom-nav .bottom {
        display: flex;
        align-items: center;
        height: 58px;
        gap: 18px;
        margin-top: 0;
    }

    /* 본문 */
    .page-wrapper {
        padding: 90px 20px 0; /* 상단 네비 피해서 시작 */
        box-sizing: border-box;
    }

    .page-title {
        font-size: 20px;
        font-weight: 600;
        margin-bottom: 6px;
    }

    .page-desc {
        font-size: 13px;
        color: #555;
        margin-bottom: 14px;
    }

    .back-link {
        display: inline-block;
        font-size: 13px;
        color: #333;
        margin-bottom: 12px;
        text-decoration: none;
    }

    /* 검색 영역 */
    .search-box {
        margin-bottom: 16px;
    }

    .search-box label {
        font-size: 13px;
        display: block;
        margin-bottom: 4px;
    }

    .search-row {
        display: flex;
        gap: 6px;
    }

    .search-row input[type="text"] {
        flex: 1;
        height: 32px;
        border-radius: 16px;
        border: 1px solid #CCCCCC;
        padding: 0 10px;
        font-size: 13px;
        box-sizing: border-box;
        background: #FFFFFF;
    }

    .search-row button {
        padding: 0 14px;
        border-radius: 16px;
        border: none;
        background: #D3F36B;
        font-size: 13px;
        cursor: pointer;
        white-space: nowrap;
    }

    /* 섹션 제목 */
    .section-title {
        margin-top: 18px;
        margin-bottom: 8px;
        font-weight: 600;
        font-size: 14px;
    }

    /* 레시피 리스트: 한 줄에 하나 */
    .recipe-list {
        display: flex;
        flex-direction: column;
        gap: 10px;
    }

    .recipe-item {
        display: flex;
        gap: 10px;
        padding: 10px;
        border-radius: 12px;
        background-color: #FFFFFF;
        box-shadow: 0 1px 4px rgba(0,0,0,0.12);
        cursor: pointer;
        box-sizing: border-box;
    }

    .recipe-thumb {
        width: 80px;
        height: 80px;
        border-radius: 10px;
        background-color: #EDEDED;
        display: flex;
        justify-content: center;
        align-items: center;
        font-size: 26px;
    }

    .recipe-info {
        flex: 1;
        display: flex;
        flex-direction: column;
        gap: 4px;
        min-width: 0;
    }

    .recipe-title {
        font-size: 14px;
        font-weight: 600;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .recipe-author {
        font-size: 12px;
        color: #666;
    }

    .recipe-desc {
        font-size: 12px;
        color: #444;
        max-height: 2.6em;
        overflow: hidden;
        text-overflow: ellipsis;
    }

    .badge-near {
        display: inline-block;
        padding: 2px 6px;
        font-size: 10px;
        color: #fff;
        background: #e67e22;
        border-radius: 6px;
        margin-bottom: 2px;
        align-self: flex-start;
    }

    .empty-text {
        font-size: 12px;
        color: #777;
        padding: 8px 2px;
    }
    .recipe-thumb {
    width: 80px;
    height: 80px;
    border-radius: 12px;
    overflow: hidden;
    background: #eaeaea;
    flex-shrink: 0;
    margin-right: 10px;
}
.recipe-thumb img {
    width: 100%;
    height: 100%;
    object-fit: cover; /* 이미지 크기 상관 없이 프레임에 딱 맞게 */
}
    
    </style>
</head>
<body>


<div class="contaioner">
    <!-- 상단 네비 -->
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <img src="../images/topnav/back.svg" alt="뒤로가기"
                     onclick="history.back()" style="cursor:pointer;"/>
            </div>
            <div class="text">레시피</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <!-- 본문 -->
    <div class="page-wrapper">
        <div class="page-title">레시피 조회</div>
        <p class="page-desc">
            <strong><%= userName %></strong> 님, 레시피를 검색하고 살펴보세요.
        </p>

        <a href="index.jsp" class="back-link">← 메인으로 돌아가기</a>

        <!-- 검색 폼 -->
        <form method="get" action="recipe_list.jsp" class="search-box">
            <label>레시피 검색</label>
            <div class="search-row">
                <input type="text" name="q"
                       value="<%= q %>"
                       placeholder="레시피 제목을 입력하세요">
                <% if (nearParam != null && !nearParam.trim().isEmpty()) { %>
                    <input type="hidden" name="near_ing_ids" value="<%= nearParam %>">
                <% } %>
                <button type="submit">검색</button>
            </div>
        </form>

       <!-- 내가 등록한 레시피 -->
<div class="section-title">내가 등록한 레시피</div>
<div class="recipe-list">
<%
    if (myRecipes.isEmpty()) {
%>
    <div class="empty-text">등록한 레시피가 없습니다.</div>
<%
    } else {
        for (Recipe r : myRecipes) {
%>
    <div class="recipe-item"
         onclick="location.href='recipe_detail.jsp?recipe_id=<%= r.recipeId %>'">
        <!-- 내 레시피 썸네일 -->
<div class="recipe-thumb">
    <img src="../images/recipe/<%= r.recipeId %>.png"
         onerror="this.onerror=null; this.src='../images/recipe/default.png';" />
</div>

        <div class="recipe-info">
            <div class="recipe-title"><%= r.title %></div>
            <div class="recipe-author">작성자: 나 ( <%= userName %> )</div>
            <div class="recipe-desc">
                <%= (r.description != null ? r.description : "") %>
            </div>
        </div>
    </div>
<%
        }
    }
%>
</div>


        <!-- 일반 레시피 -->
        <div class="section-title" style="margin-top:18px;">일반 레시피 (다른 사용자)</div>
        <div class="recipe-list">
        <%
            if (otherRecipes.isEmpty()) {
        %>
            <div class="empty-text">표시할 레시피가 없습니다.</div>
        <%
            } else {
                for (Recipe r : otherRecipes) {
        %>
            <div class="recipe-item"
     onclick="location.href='recipe_detail.jsp?recipe_id=<%= r.recipeId %>'">
    <!-- 일반 레시피 썸네일 -->
<div class="recipe-thumb">
    <img src="../images/recipe/<%= r.recipeId %>.png"
         onerror="this.onerror=null; this.src='../images/recipe/default.png';" />
</div>


    <div class="recipe-info">
        <div class="recipe-title"><%= r.title %></div>
        <div class="recipe-author">작성자: 나 ( <%= userName %> )</div>
        <div class="recipe-desc">
            <%= (r.description != null ? r.description : "") %>
        </div>
    </div>
</div>
        <%
                } // end for
            } // end else
        %>
        </div>
    </div>

    <!-- 하단 네비 -->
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
