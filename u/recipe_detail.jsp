<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>레시피 상세보기</title>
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
            padding-bottom: 80px; /* 하단 네비 */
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

        /* 본문 래퍼 */
        .page-wrapper {
            padding: 90px 20px 0;
            box-sizing: border-box;
        }
        .page-title {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 4px;
        }
        .page-desc {
            font-size: 13px;
            color: #555;
            margin-bottom: 10px;
        }
        .back-link {
            font-size: 13px;
            color: #333;
            margin-bottom: 14px;
            text-decoration: none;
            display: inline-block;
        }

        /* 상단 레시피 정보 (이미지 + 메타) */
        .top-area {
            display: flex;
            gap: 12px;
            margin-bottom: 18px;
        }
        .recipe-image {
            width: 140px;
            height: 140px;
            border-radius: 14px;
            background: #f3f3f3;
            display: flex;
            align-items: center;
            justify-content: center;
            box-sizing: border-box;
            overflow: hidden;
        }
        .recipe-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .recipe-meta {
            flex: 1;
            display: flex;
            flex-direction: column;
            gap: 6px;
            min-width: 0;
        }
        .recipe-title {
            font-size: 16px;
            font-weight: 700;
            word-break: keep-all;
        }
        .recipe-author {
            font-size: 12px;
            color: #555;
        }
        .recipe-desc {
            font-size: 12px;
            color: #444;
            line-height: 1.4;
            max-height: 4.2em;
            overflow: hidden;
        }

        /* 섹션 공통 */
        .section-title {
            margin-top: 18px;
            margin-bottom: 6px;
            font-weight: 600;
            font-size: 14px;
        }

        /* 재료 카드들 */
        .item-grid {
    display: flex;
    flex-wrap: wrap;
    gap: 6px;          /* 간격 조금만 줄여서 네 개가 들어가게 */
}

.item-card {
    width: calc(25% - 4.5px);  /* ✅ 한 줄에 4개 */
    min-height: 70px;
    border-radius: 10px;
    background: #FFFFFF;
    box-sizing: border-box;
    padding: 6px;
    font-size: 10px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.08);
    display: flex;
    flex-direction: column;
    justify-content: center;
    text-align: center;
}

        .item-name {
            font-weight: 600;
            margin-bottom: 2px;
        }
        .item-qty {
            color: #555;
        }

        /* 없는 재료 */
        .missing-list {
            margin-top: 4px;
            padding-left: 16px;
        }
        .missing-list li {
            margin-bottom: 4px;
            color: #c0392b;
            font-size: 12px;
        }

        /* 단계 리스트 */
        .step-list {
            margin-top: 4px;
            padding-left: 16px;
        }
        .step-item {
            margin-bottom: 10px;
        }
        .step-no {
            font-weight: 600;
            font-size: 12px;
            margin-bottom: 2px;
        }
        .step-text {
            border-radius: 10px;
            padding: 8px;
            background: #FFFFFF;
            font-size: 12px;
            line-height: 1.5;
            white-space: pre-line;
            box-shadow: 0 1px 4px rgba(0,0,0,0.08);
        }

        .empty-text {
            font-size: 12px;
            color: #777;
        }
        .recipe-meta {
    flex: 1;
    background: #FFFFFF;     /* 하얀색 카드 */
    padding: 12px;           /* 여백 */
    border-radius: 12px;     /* 귀엽고 부드러운 모서리 */
    box-shadow: 0 1px 4px rgba(0,0,0,0.12); /* 은은한 그림자 */
}

/* 부족한 재료 섹션 */
.missing-section {
    margin-top: 8px;
    margin-bottom: 4px;
}

.missing-btn {
    margin-top: 6px;
    padding: 6px 12px;
    font-size: 13px;
    border-radius: 999px;
    border: none;
    background: #e67e22;
    color: #fff;
    cursor: pointer;
}

/* 모달 공통 */
.modal-backdrop {
    position: fixed;
    inset: 0; /* top:0; left:0; right:0; bottom:0; */
    background: rgba(0,0,0,0.35);
    display: none;              /* 기본은 숨김 */
    align-items: center;
    justify-content: center;
    z-index: 2000;
}

.modal-backdrop.show {
    display: flex;
}

.modal-card {
    width: 85%;
    max-width: 340px;
    background: #ffffff;
    border-radius: 16px;
    padding: 16px 18px 14px;
    box-sizing: border-box;
    box-shadow: 0 4px 12px rgba(0,0,0,0.2);
    font-size: 13px;
}

.modal-title {
    font-size: 15px;
    font-weight: 600;
    margin-bottom: 4px;
}

.modal-sub {
    font-size: 12px;
    color: #666;
    margin-bottom: 10px;
}

.modal-item-list {
    max-height: 180px;
    overflow-y: auto;
    margin-bottom: 10px;
    padding-right: 2px;
}

.modal-item-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 4px 0;
    border-bottom: 1px solid #f2f2f2;
}

.modal-item-name {
    font-weight: 500;
}

.modal-item-qty {
    font-size: 12px;
    color: #555;
}

/* 버튼들 */
.modal-actions {
    display: flex;
    gap: 8px;
    justify-content: flex-end;
    margin-top: 6px;
}

.primary-btn,
.secondary-btn {
    flex: 1;
    padding: 8px 10px;
    font-size: 13px;
    border-radius: 999px;
    border: none;
    cursor: pointer;
}

.primary-btn {
    background: #e67e22;
    color: #fff;
}

.secondary-btn {
    background: #f0f0f0;
    color: #333;
}

        
    </style>
</head>
<%
    // 0. 한글 & 세션 체크
    request.setCharacterEncoding("UTF-8");

    Integer userId   = (Integer)session.getAttribute("user_id");
    String  userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 1. 요청 파라미터에서 recipe_id 가져오기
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
    <p style="color:red;">잘못된 레시피 번호입니다.</p>
    <p><a href="recipe_list.jsp">← 레시피 목록으로 돌아가기</a></p>
<%
        return;
    }

    // 2. DB 관련 변수
    Connection conn = null;
    PreparedStatement pstmtRecipe  = null;
    PreparedStatement pstmtItems   = null;
    PreparedStatement pstmtSteps   = null;
    PreparedStatement pstmtLots    = null;
    ResultSet rsRecipe  = null;
    ResultSet rsItems   = null;
    ResultSet rsSteps   = null;
    ResultSet rsLots    = null;

    // 3. 레시피 기본 정보 변수
    String recipeTitle       = null;
    String recipeDescription = null;
    String authorName        = null;

    // 4. 레시피 단계 저장용 클래스 & 리스트
    class Step {
        int stepNo;
        String instruction;
    }
    List<Step> stepList = new ArrayList<Step>();

    // 5. 재료 저장용 클래스 & 리스트
    class Item {
        int ingredientId;
        String ingredientName;
        String quantityStr;
        String unit;
    }
    List<Item> itemList = new ArrayList<Item>();

    // 6. 없는 재료 판별용
    List<Integer> neededIngredientIds = new ArrayList<Integer>(); // 레시피에 필요한 재료 id들
    Set<Integer> missingIngredientIds = new HashSet<Integer>();   // 냉장고에 없는 재료 id들

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // ==============================
        // 7. 레시피 기본 정보
        // ==============================
        String sqlRecipe =
            "SELECT r.recipe_id, r.title, r.description, u.name AS author_name " +
            "FROM recipes r " +
            "LEFT JOIN users u ON r.author_id = u.user_id " +
            "WHERE r.recipe_id = ?";

        pstmtRecipe = conn.prepareStatement(sqlRecipe);
        pstmtRecipe.setInt(1, recipeId);
        rsRecipe = pstmtRecipe.executeQuery();

        if (rsRecipe.next()) {
            recipeTitle       = rsRecipe.getString("title");
            recipeDescription = rsRecipe.getString("description");
            authorName        = rsRecipe.getString("author_name");
        } else {
%>
    <p style="color:red;">해당 레시피를 찾을 수 없습니다.</p>
    <p><a href="recipe_list.jsp">← 레시피 목록으로 돌아가기</a></p>
<%
            return;
        }

        if (authorName == null)        authorName        = "알 수 없음";
        if (recipeDescription == null) recipeDescription = "";

        // ==============================
        // 8. 레시피 재료 목록
        // ==============================
        String sqlItems =
            "SELECT ri.recipe_item_id, ri.ingredient_id, ri.quantity, ri.unit, " +
            "       i.name AS ingredient_name " +
            "FROM recipe_items ri " +
            "JOIN ingredients i ON ri.ingredient_id = i.ingredient_id " +
            "WHERE ri.recipe_id = ? " +
            "ORDER BY ri.recipe_item_id ASC";

        pstmtItems = conn.prepareStatement(sqlItems);
        pstmtItems.setInt(1, recipeId);
        rsItems = pstmtItems.executeQuery();

        while (rsItems.next()) {
            Item it = new Item();
            it.ingredientId   = rsItems.getInt("ingredient_id");
            it.ingredientName = rsItems.getString("ingredient_name");
            java.math.BigDecimal qtyDec = rsItems.getBigDecimal("quantity");
            it.quantityStr = (qtyDec != null) ? qtyDec.toPlainString() : "0";
            it.unit        = rsItems.getString("unit");

            if (it.ingredientName == null) it.ingredientName = "";
            if (it.unit == null)           it.unit = "";

            itemList.add(it);
            neededIngredientIds.add(it.ingredientId);
        }

        // ==============================
        // 9. 레시피 단계 목록
        // ==============================
        String sqlSteps =
            "SELECT step_no, instruction " +
            "FROM recipe_steps " +
            "WHERE recipe_id = ? " +
            "ORDER BY step_no ASC";

        pstmtSteps = conn.prepareStatement(sqlSteps);
        pstmtSteps.setInt(1, recipeId);
        rsSteps = pstmtSteps.executeQuery();

        while (rsSteps.next()) {
            Step s = new Step();
            s.stepNo      = rsSteps.getInt("step_no");
            s.instruction = rsSteps.getString("instruction");
            if (s.instruction == null) {
                s.instruction = "";
            }
            stepList.add(s);
        }

        // ==============================
        // 10. 내 냉장고에 있는 재료 가져오기
        // ==============================
        if (!neededIngredientIds.isEmpty()) {
            StringBuilder sb = new StringBuilder();
            sb.append("SELECT DISTINCT ingredient_id ");
            sb.append("FROM lots ");
            sb.append("WHERE user_id = ? ");
            sb.append("  AND status_code = 1 ");
            sb.append("  AND quantity > 0 ");
            sb.append("  AND ingredient_id IN (");
            for (int i = 0; i < neededIngredientIds.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append("?");
            }
            sb.append(")");

            pstmtLots = conn.prepareStatement(sb.toString());
            int idx = 1;
            pstmtLots.setInt(idx++, userId);
            for (Integer ingId : neededIngredientIds) {
                pstmtLots.setInt(idx++, ingId);
            }

            rsLots = pstmtLots.executeQuery();

            Set<Integer> haveSet = new HashSet<Integer>();
            while (rsLots.next()) {
                haveSet.add(rsLots.getInt("ingredient_id"));
            }

            for (Integer ingId : neededIngredientIds) {
                if (!haveSet.contains(ingId)) {
                    missingIngredientIds.add(ingId);
                }
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
%>
    <p style="color:red;">레시피 상세 조회 중 오류가 발생했습니다.</p>
    <p><a href="recipe_list.jsp">← 레시피 목록으로 돌아가기</a></p>
<%
        return;
    } finally {
        try { if (rsLots   != null) rsLots.close(); }   catch (Exception ignore) {}
        try { if (pstmtLots!= null) pstmtLots.close(); }catch (Exception ignore) {}
        try { if (rsSteps  != null) rsSteps.close(); }  catch (Exception ignore) {}
        try { if (pstmtSteps!=null) pstmtSteps.close(); }catch (Exception ignore) {}
        try { if (rsItems  != null) rsItems.close(); }  catch (Exception ignore) {}
        try { if (pstmtItems!=null) pstmtItems.close(); }catch (Exception ignore) {}
        try { if (rsRecipe != null) rsRecipe.close(); } catch (Exception ignore) {}
        try { if (pstmtRecipe!=null)pstmtRecipe.close(); }catch (Exception ignore) {}
        try { if (conn     != null) conn.close(); }     catch (Exception ignore) {}
    }

    // 여기까지 오면 데이터 다 준비 완료
%>

<div class="contaioner">
    <!-- 상단 네비 -->
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <img src="../images/topnav/back.svg" alt="뒤로가기"
                     onclick="history.back()" style="cursor:pointer;"/>
            </div>
            <div class="text">레시피 상세</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <!-- 본문 -->
    <div class="page-wrapper">
        <div class="page-title">레시피 상세보기</div>
        <p class="page-desc">
            <strong><%= userName %></strong> 님, 선택한 레시피를 확인해보세요.
        </p>
        <a href="recipe_list.jsp" class="back-link">← 레시피 목록으로 돌아가기</a>

        <!-- 상단: 이미지 + 메타 -->
        <div class="top-area">
            <div class="recipe-image">
                <img src="../images/recipe/<%= recipeId %>.png"
                     alt="<%= recipeTitle %> 이미지"
                     onerror="this.onerror=null; this.src='../images/recipe/default.png';">
            </div>

            <div class="recipe-meta">
                <div class="recipe-title"><%= recipeTitle %></div>
                <div class="recipe-author">작성자: <%= authorName %></div>
                <div class="recipe-desc"><%= recipeDescription %></div>
            </div>
        </div>

        <!-- 레시피 재료 -->
        <div class="section-title">레시피 재료</div>
        <div class="item-grid">
        <%
            if (itemList.isEmpty()) {
        %>
            <div class="empty-text">등록된 재료가 없습니다.</div>
        <%
            } else {
                for (Item it : itemList) {
        %>
            <div class="item-card">
                <div class="item-name"><%= it.ingredientName %></div>
                <div class="item-qty"><%= it.quantityStr %> <%= it.unit %></div>
            </div>
        <%
                }
            }
        %>
        </div>

<!-- 내 냉장고에 없는 재료 -->
<div class="section-title">내 냉장고에 없는 재료</div>
<div class="missing-section">
<%
    boolean hasMissing = !missingIngredientIds.isEmpty();
    if (!hasMissing) {
%>
    <p style="font-size:0.9em; color:#555;">필요한 재료가 모두 냉장고에 있습니다.</p>
<%
    } else {
%>
    <p style="font-size:0.9em; color:#555;">
        부족한 재료를 살펴보고 담아보세요. 
    </p>
    <button type="button" class="missing-btn" onclick="openMissingModal()">
        부족한 재료 보기
    </button>
<%
    }
%>
</div>

<% if (hasMissing) { %>
<!-- 부족한 재료 모달 -->
<div id="missingModal" class="modal-backdrop" onclick="closeMissingModal()">
    <div class="modal-card" onclick="event.stopPropagation();">
        <div class="modal-title">부족한 재료</div>
            <p style="font-size:0.9em; color:#555;">
        		부족한 재료를 한 번에 장바구니에 담을 수 있어요.
    		</p>

        <div class="modal-item-list">
        <%
            for (Item it : itemList) {
                if (missingIngredientIds.contains(it.ingredientId)) {
        %>
            <div class="modal-item-row">
                <div class="modal-item-name"><%= it.ingredientName %></div>
                <div class="modal-item-qty">
                    <%= it.quantityStr %> <%= it.unit %>
                </div>
            </div>
        <%
                }
            }
        %>
        </div>
                <!-- 🔥 부족한 재료 장바구니로 보내기 -->
        <form method="post" action="cart_add_missing.jsp">
            <!-- 어떤 레시피에서 온 건지 -->
            <input type="hidden" name="recipe_id" value="<%= recipeId %>">

        <%
            // 부족한 재료만 hidden 으로 넘기기 (id + 필요 수량)
            for (Item it : itemList) {
                if (missingIngredientIds.contains(it.ingredientId)) {
        %>
            <input type="hidden" name="ingredient_id"
                   value="<%= it.ingredientId %>">
            <input type="hidden" name="ingredient_qty_<%= it.ingredientId %>"
                   value="<%= it.quantityStr %>">
        <%
                }
            }
        %>

            <div class="modal-actions">
                <!-- 모달 닫기 버튼 -->
                <button type="button"
                        class="secondary-btn"
                        onclick="closeMissingModal()">
                    닫기
                </button>

                <!-- ✅ cart_add_missing.jsp 로 제출되는 버튼 -->
                <button type="submit" class="primary-btn">
                    부족한 재료 담기
                </button>
            </div>
        </form>

    </div>
</div>
<% } %>


        <!-- 레시피 순서 -->
        <div class="section-title">레시피 순서</div>
        <%
            if (stepList.isEmpty()) {
        %>
            <p class="empty-text">등록된 레시피 단계가 없습니다.</p>
        <%
            } else {
        %>
            <ol class="step-list">
        <%
                for (Step s : stepList) {
        %>
                <li class="step-item">
                    <div class="step-no"><%= s.stepNo %>번</div>
                    <div class="step-text"><%= s.instruction %></div>
                </li>
        <%
                }
        %>
            </ol>
        <%
            }
        %>

        <div style="margin-top:10px;">
            <a href="recipe_list.jsp" class="back-link">← 레시피 목록으로 돌아가기</a>
        </div>
    </div>
<!-- 조리 시작 버튼 영역 -->
<div style="margin-top: 20px; text-align: right;">
    <form method="post" action="cook_recipe.jsp"
          onsubmit="return confirm('이 레시피로 조리를 시작할까요? 필요한 재료가 냉장고에서 차감됩니다.');">
        <input type="hidden" name="recipe_id" value="<%= recipeId %>">
        <button type="submit"
                style="padding:8px 14px; border-radius:12px; border:none;
                       background:#D3F36B; font-size:13px; cursor:pointer;">
            이 레시피로 조리 시작하기
        </button>
    </form>
</div>

    <!-- 하단 네비 -->
    <div class="bottom-nav">
        <nav class="bottom">
            <a href="index.jsp"><img src="../images/bottomnav/homeSelected.svg" alt="홈"/></a>
            <a href="recipe_list.jsp"><img src="../images/bottomnav/recipe.svg" alt="레시피"/></a>
            <a href="store.html"><img src="../images/bottomnav/buy.svg" alt="스토어"/></a>
            <a href="story.html"><img src="../images/bottomnav/story.svg" alt="스토리"/></a>
        </nav>
    </div>
</div>
<script>
function openMissingModal() {
    var el = document.getElementById('missingModal');
    if (el) el.classList.add('show');
}

function closeMissingModal() {
    var el = document.getElementById('missingModal');
    if (el) el.classList.remove('show');
}
</script>


</body>
</html>
