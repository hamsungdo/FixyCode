<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
    request.setCharacterEncoding("UTF-8");

    // 1. 로그인 체크
    Integer userId = (Integer)session.getAttribute("user_id");
    String userName = (String)session.getAttribute("user_name");

    if (userId == null) {
        response.sendRedirect("../login.jsp");
        return;
    }

    // 2. DB 조회 준비
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        String url    = "jdbc:mysql://localhost:3306/Fixy?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Seoul";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(url, dbUser, dbPass);

        // 소진 임박 재료 상위 3개
        String sql =
            "SELECT " +
            "  l.lot_id, " +
            "  l.ingredient_id, " +
            "  i.name AS ingredient_name, " +
            "  l.quantity, " +
            "  i.default_unit, " +
            "  l.recommended_date, " +
            "  l.quality_code " +
            "FROM lots l " +
            "JOIN ingredients i ON l.ingredient_id = i.ingredient_id " +
            "WHERE l.user_id = ? " +
            "  AND l.status_code = 1 " +              // 보유중
            "  AND l.recommended_date IS NOT NULL " +
            "ORDER BY l.recommended_date ASC " +
            "LIMIT 3";

        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, userId.intValue());
        rs = pstmt.executeQuery();
%>

<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>FIXY</title>
<style>
@charset "utf-8";
body {
    margin: 0;
    font-family: "Noto Sans KR";
}

.contaioner{
    width: 393px;
    margin-left: auto;
    margin-right: auto;
    background-color: #FAFAE2;
    height: 1066px;
    position: relative;
}

.contaioner .topnav {
    position: fixed;
    display: flex;
    background-color: #FFFFFF;
    padding-top: 6px;
    padding-right: 20px;
    padding-left: 20px;
    padding-bottom: 6px;
    z-index: 1000;
}

.contaioner .topnav .top {
    width: 353px;
    height: 39px;
    padding-top: 5px;
    display: flex;
    gap: 262px;
}
.top .logo  {
    width: 63px;
    height: 33px;
    font-family: "Ownglyph PDH";
    font-size: 30px;
}

.topnav .top img {
    margin-right: 7px;
}

.contaioner .bottom-nav {
    background-color: #FFFFFF;
    position: fixed;
    height: 65px;
    bottom: 0;
    border-top-right-radius: 30px;
    border-top-left-radius: 30px;
    display: flex;
    padding-top: 4px;
    padding-right: 31px;
    padding-left: 32px;
    justify-content: center;
    box-shadow: 0 -2px 5px 0 rgba(0, 0, 0, 0.25);
    z-index: 1999;
}

.contaioner .bottom-nav .bottom {
    display: flex;
    align-items: center;
    height: 58px;
    gap: 18px;
    margin-top: 0px;
}

.contaioner .fairy {
    position: relative;
    margin-top: 0px;
    padding-top: 20px;
}
.contaioner .fairy .img1 {
    position:absolute;
    z-index: 1;
}
.contaioner .fairy .img2 {
    position:absolute;
    z-index: 2;
    top:100px;
    left:132px;
}
.contaioner main {
    position: relative;
}
.contaioner main .img1 {
    position:absolute;
    z-index: 1;
    top:140px;
    left:139px;
}
.contaioner main .text {
    position: absolute;
    width: 210px;
    height: 130px;
    top: 190px;
    left: 149px;
    z-index: 2;
    color: #FFFFFF;
    text-align: center;
}

main .text table {
    margin-left: 0px;
}

.contaioner main .freeze {
    width: 160px;
    height: 90px;
    position:absolute;
    z-index: 4;
    top: 305px;
    left: 45px;
}
.contaioner main .chilled {
    width: 168px;
    height: 115px;
    position: absolute;
    z-index: 4;
    top: 400px;
    left: 40px;
}
.contaioner main .other {
    width: 138px;
    height: 115px;
    position: absolute;
    z-index: 4;
    top: 400px;
    left: 215px;
}

.contaioner main .img2 {
    position:absolute;
    z-index: 3;
    top:290px;
    left:0;
}
.contaioner .newbotton {
    border-radius: 20px;
    background-color: #D3F36B;
    width: 191px;
    height: 38px;
    margin-top: 600px;
    margin-left: 101px;
    font-size: 15px;
    font-weight: 300;
    line-height: 30px;
    text-align: center;
    border: none;
}
.contaioner .todaybest {
    width: 353px;
    height: 152px;
    margin-left: 20px;
    margin-top: 47px;
}
.contaioner .todaybest .img1 {
    margin-bottom: 5px;
}
.fairy .fairy-speech {
    position: absolute;
    top: 95px;
    left: 150px;
    width: 200px;
    font-size: 12px;
    line-height: 1.4;
    text-align: center;
    color: #4A4A4A;

    z-index: 3;

    background: transparent;
}
.text table td {
    font-size: 11px;
    line-height: 1.35;
}

/* 오늘의 추천 레시피 – 카드 리스트 */
.todaybest-list {
    margin-top: 8px;
    display: flex;
    flex-direction: column;
    gap: 8px;
}

/* 각각의 레시피 미리보기 카드 */
.recipe-preview-card {
    background-color: #FFFFFF;
    border-radius: 12px;
    box-shadow: 0 1px 4px rgba(0,0,0,0.12);
    padding: 8px 10px;
    font-size: 12px;
    color: #333;
    box-sizing: border-box;
}

.recipe-preview-title {
    font-size: 13px;
    font-weight: 600;
    margin-bottom: 3px;
}

.recipe-preview-meta {
    font-size: 11px;
    color: #666;
}

.recipe-preview-link {
    display: inline-block;
    margin-top: 4px;
    font-size: 11px;
    color: #6A7A00;
    text-decoration: none;
}

.recipe-preview-link:hover {
    text-decoration: underline;
}
.logout-btn-box {
    background: #FFF;
    border: 1px solid #ddd;
    border-radius: 10px;
    padding: 4px 10px;
    font-size: 12px;
    color: #333;
    text-decoration: none;
}

.logout-btn-box:hover {
    background: #f3f3f3;
}
/* 화면 구석에 살짝 떠 있는 로그아웃 버튼 */
.floating-logout {
    position: fixed;
    right: 12px;
    top: 12px;
    z-index: 3000;

    background: #FFFFFF;
    border: 1px solid #ddd;
    border-radius: 14px;
    padding: 4px 10px;

    font-size: 11px;
    color: #333;
    text-decoration: none;

    box-shadow: 0 1px 3px rgba(0,0,0,0.15);
}

.floating-logout:hover {
    background: #f3f3f3;
}
/* FIXY 화면 안 오른쪽 위에 붙는 로그아웃 버튼 */
.logout-floating-in-container {
    position: absolute;
    top: 60px;      /* 상단 네비 아래로 조금 내리기 */
    right: 20px;    /* 컨테이너 오른쪽에서 20px 안쪽 */

    background: #FFFFFF;
    border: 1px solid #ddd;
    border-radius: 14px;
    padding: 4px 10px;

    font-size: 11px;
    color: #333;
    text-decoration: none;

    box-shadow: 0 1px 3px rgba(0,0,0,0.15);
    z-index: 1500;  /* 요정/보드보다 위, 네비보다 아래/주변 느낌 */
}

.logout-floating-in-container:hover {
    background: #f3f3f3;
}


</style>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>

<body>
<div class="contaioner">
<a href="../logout.jsp" class="logout-floating-in-container">로그아웃</a>
  <div class="topnav">
    <nav class="top">
      <div class="logo">FIXY</div>
      <a href="cart.jsp">
  <img src="../images/topnav/shopping-cart.svg" alt="장바구니" width="28" height="28" />

</a>
    </nav>
  </div>
  <aside class="fairy">
  
    <img class="img1" src="../images/dashboard/fairyhi.svg" alt=""/><br>
    <img class="img2" src="../images/dashboard/fairytext.svg" alt=""/>
 	<div id="fairy-speech-root" class="fairy-speech"></div> 
 	
  </aside>
  <main>
    <img class="img1" src="../images/dashboard/board.svg" alt=""/>
    <div class="text">
      임박한 재료<br>
      <table>
        <%
            boolean hasData = false;
            while (rs.next()) {
                hasData = true;
                String ingName  = rs.getString("ingredient_name");
                String qtyStr   = rs.getString("quantity");        // DECIMAL -> 문자열로 출력
                String unit     = rs.getString("default_unit");
                java.sql.Date recmd = rs.getDate("recommended_date");
                int qCode       = rs.getInt("quality_code");

                if (ingName == null) ingName = "";
                if (qtyStr == null)  qtyStr  = "0";
                if (unit == null)    unit    = "";
        %>
            <tr>
                <td><%= ingName %></td>
                <td>
                    <%= qtyStr %><%= unit %>
                    (
                    <%
                        if (qCode == 1)      out.print("상");
                        else if (qCode == 2) out.print("중");
                        else if (qCode == 3) out.print("하");
                        else                 out.print("알 수 없음");
                    %>,
                    <%= (recmd != null ? recmd.toString() : "-") %>
                    )
                </td>
            </tr>
        <%
            } // while 끝

            if (!hasData) {
        %>
            <tr>
                <td colspan="2">소진이 임박한 재료가 없습니다.</td>
            </tr>
        <%
            }
        %>
      </table>
    </div>
    <!-- 보관 방식 별 버튼 (JSP 기능: fridge.jsp로 이동) -->
    <div class="freeze" onmousedown="showFreeze()" onmouseup="hideFreezeAndGo()" ontouchstart="showFreeze()" ontouchend="hideFreezeAndGo()">
      <img id="freezeOverlay" src="../images/dashboard/freeze-button.svg" style="display:none; width:100%;">
    </div>
    <div class="chilled" onmousedown="showchilled()" onmouseup="hidechilledAndGo()" ontouchstart="showchilled()" ontouchend="hidechilledAndGo()">
      <img id="chilledOverlay" src="../images/dashboard/chilled-button.svg" style="display:none; width:100%;">
    </div>
    <div class="other" onmousedown="showother()" onmouseup="hideotherAndGo()" ontouchstart="showother()" ontouchend="hideotherAndGo()">
      <img id="otherOverlay" src="../images/dashboard/other-button.svg" style="display:none; width:100%;">
    </div>
    <img class="img2" src="../images/dashboard/fridge_shortcut.svg" alt="">
    
  </main>

  <!-- 재고/로트 추가: lot_add.jsp 로 연결 -->
  <a href="lot_add.jsp">
    <button class="newbotton">새로운 재료 등록</button>
  </a>

  <div class="todaybest">
    오늘의 추천 레시피 &nbsp;
    <img class="img1" src="../images/dashboard/line.svg" width="211" height="1" alt=""/>

    <div class="best recipe">
      <%
          PreparedStatement pstmt2 = null;
          ResultSet rs2 = null;
          try {
              // ★ 최근 등록된 레시피 상위 3개 (원하면 ORDER BY 바꿔도 됨)
              String sqlRecipes =
                  "SELECT r.recipe_id, r.title, u.name AS author_name " +
                  "FROM recipes r " +
                  "LEFT JOIN users u ON r.author_id = u.user_id " +
                  "ORDER BY r.recipe_id DESC " +
                  "LIMIT 3";

              pstmt2 = conn.prepareStatement(sqlRecipes);
              rs2 = pstmt2.executeQuery();

              boolean hasRecipe = false;
      %>
      <div class="todaybest-list">
        <%
            while (rs2.next()) {
                hasRecipe = true;
                int    rid   = rs2.getInt("recipe_id");
                String title = rs2.getString("title");
                String aname = rs2.getString("author_name");

                if (title == null) title = "";
                if (aname == null) aname = "알 수 없음";
        %>
        <!-- 🔳 레시피 네모 박스 -->
        <div class="recipe-preview-card">
          <div class="recipe-preview-title">
            <%= title %>
          </div>
          <div class="recipe-preview-meta">
            작성자: <%= aname %> · 레시피 ID: <%= rid %>
          </div>
          <!-- 개별 레시피 상세 페이지가 있으면 링크 교체 -->
          <a href="recipe_list.jsp" class="recipe-preview-link">
            전체 레시피 보러가기
          </a>
          
        </div>
        <%
            } // while 끝

            if (!hasRecipe) {
        %>
        <div class="recipe-preview-card">
          <div class="recipe-preview-meta">
            아직 등록된 레시피가 없습니다.
          </div>
        </div>
        <%
            }
        %>
      </div>

      <div style="margin-top: 6px;">
        <a href="recipe_list.jsp" style="text-decoration:none; color:#333; font-size:12px;">
          ➜ 레시피 목록 전체 보기
        </a>
      </div>

      <%
          } finally {
              if (rs2 != null)  try { rs2.close(); } catch (Exception ig) {}
              if (pstmt2 != null) try { pstmt2.close(); } catch (Exception ig) {}
          }
      %>
    </div>
  </div>


  <div class="bottom-nav">
    <nav class="bottom">
      <!-- 대시보드: 현재 페이지(index.jsp) -->
      <a href="index.jsp"><img src="../images/bottomnav/homeSelected.svg" alt=""/></a>
      <!-- 레시피: JSP 리스트 페이지로 연결 -->
      <a href="recipe_list.jsp"><img src="../images/bottomnav/recipe.svg" alt=""/></a>
      <!-- 나머지는 기존  그대로 두었음. 필요하면 .jsp로 바꿔줘도 됨 -->
      <a href="product_list.jsp"><img src="../images/bottomnav/buy.svg" alt=""/></a>
      <a href="story.html"><img src="../images/bottomnav/story.svg" alt=""/></a>
    </nav>
  </div>
</div>

<script>
function showFreeze() {
    document.getElementById("freezeOverlay").style.display = "block";
}
function hideFreezeAndGo() {
    document.getElementById("freezeOverlay").style.display = "none";
    // JSP 기능: FREEZE 보관 방식 재고 보기
    window.location.href = "fridge.jsp?storage=FREEZE";
}

function showchilled() {
    document.getElementById("chilledOverlay").style.display = "block";
}
function hidechilledAndGo() {
    document.getElementById("chilledOverlay").style.display = "none";
    // JSP 기능: FRIDGE(냉장) 재고 보기
    window.location.href = "fridge.jsp?storage=FRIDGE";
}

function showother() {
    document.getElementById("otherOverlay").style.display = "block";
}
function hideotherAndGo() {
    document.getElementById("otherOverlay").style.display = "none";
    // JSP 기능: ROOM(실온) 재고 보기
    window.location.href = "fridge.jsp?storage=ROOM";
}
</script>

<!-- ✅ React 18 UMD CDN (스크립트 밖으로!) -->
<script src="https://unpkg.com/react@18/umd/react.production.min.js" crossorigin></script>
<script src="https://unpkg.com/react-dom@18/umd/react-dom.production.min.js" crossorigin></script>

<script>
// ⭐ JSP에서 받아온 사용자 이름을 JS로 넘겨주기
const FIXY_USER_NAME = "<%= (userName != null ? userName : "") %>";

// React에서 사용할 별칭 꺼내오기
const { useState, useEffect } = React;

// 시간대에 따라 문구를 바꿔주는 컴포넌트
function FairySpeech(props) {
    const [message, setMessage] = useState("");

    useEffect(() => {
        const now = new Date();
        const hour = now.getHours(); // 0~23

        let timeText = "";
        if (hour >= 5 && hour < 11) {
            timeText = "아침";
        } else if (hour >= 11 && hour < 17) {
            timeText = "점심";
        } else {
            timeText = "저녁";
        }

        const namePart = props.userName ? props.userName + "님, " : "";
        let msg = "";

        // 시간대별로 멘트 다르게 작성
        if (timeText === "아침") {
            msg = `${namePart}좋은 아침이에요! 오늘은 뭘 만들까요?`;
        } else if (timeText === "점심") {
            msg = `${namePart}오후도 화이팅~ 점심은 뭐 먹을지 정하셨어요? `;
        } else {
            msg = `${namePart}오늘 하루 수고했어요! 재료는 충분한지 볼까요?`;
        }

        setMessage(msg);
    }, [props.userName]);

    // JSX 대신 createElement 사용
    return React.createElement("p", null, message);
}

// 실제로 DOM에 React 컴포넌트 그리기
document.addEventListener("DOMContentLoaded", function () {
    const rootEl = document.getElementById("fairy-speech-root");
    if (!rootEl) return; // 혹시 엘리먼트 없으면 무시

    const root = ReactDOM.createRoot(rootEl);
    root.render(
        React.createElement(FairySpeech, { userName: FIXY_USER_NAME })
    );
});
</script>


</body>
</html>

<%
    } catch (Exception e) {
        // 에러가 나면 페이지에 빨간 글씨로 찍어보기
        out.println("<p style='color:red;'>[소진 임박 쿼리 오류] " + e.getMessage() + "</p>");
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ig) {}
        try { if (pstmt != null) pstmt.close(); } catch (Exception ig) {}
        try { if (conn != null) conn.close(); } catch (Exception ig) {}
    }
%>
