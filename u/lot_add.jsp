<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
    // ★ 0. 한글 인코딩 설정
    request.setCharacterEncoding("UTF-8");

    // ★ 1. 로그인 사용자 체크 (세션에서 user_id, user_name 가져오기)
    Integer userId = (Integer) session.getAttribute("user_id");
    String userName = (String) session.getAttribute("user_name");

    if (userId == null) {
        // 로그인 안 되어 있으면 로그인 페이지로 보냄
        response.sendRedirect("../login.jsp");
        return;
    }

    // ★ 2. 재고 등록 처리 (POST 요청일 때만 실행)
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String ingredientIdStr = request.getParameter("ingredient_id");
        String quantityStr    = request.getParameter("quantity");
        String expiryDateStr  = request.getParameter("expiry_date");
        String storageCodeStr = request.getParameter("storage_code");  // 1:실온, 2:냉장, 3:냉동
        String qualityStr     = request.getParameter("quality_code");  // 1:상, 2:중, 3:하
        String statusStr      = request.getParameter("status_code");   // 1:보유중, 2:소비완료, 3:폐기

        // 간단한 서버측 검증
        int ingredientId = 0;
        int storageCode  = 0;
        int qualityCode  = 1;
        int statusCode   = 1;
        double quantity  = 0.0;

        try {
            ingredientId = Integer.parseInt(ingredientIdStr);
            storageCode  = Integer.parseInt(storageCodeStr);
            qualityCode  = Integer.parseInt(qualityStr);
            statusCode   = Integer.parseInt(statusStr);
            quantity     = Double.parseDouble(quantityStr);
        } catch (Exception ex) {
%>
            <script>
                alert('입력 값이 올바르지 않습니다. 다시 확인해주세요.');
                history.back();
            </script>
<%
            return;
        }

        // 수량 범위 체크 (1 ~ 99)
        if (quantity <= 0 || quantity > 99) {
%>
            <script>
                alert('수량은 1 이상 99 이하만 입력할 수 있습니다.');
                history.back();
            </script>
<%
            return;
        }

        Connection conn = null;
        PreparedStatement pstmt = null;

        try {
            String url = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
            String dbUser = "root";
            String dbPass = "root";

            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, dbUser, dbPass);

            // ★ lots 테이블에 재고 추가
            //  - received_date : 오늘 날짜 (CURDATE())
            //  - expiry_date   : 사용자가 선택한 값 (없으면 NULL)
            //  - recommended_date : 일단 NULL
            String sql =
                "INSERT INTO lots " +
                "  (user_id, ingredient_id, quantity, received_date, expiry_date, recommended_date, quality_code, status_code) " +
                "VALUES " +
                "  (?, ?, ?, CURDATE(), ?, NULL, ?, ?)";

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, ingredientId);
            pstmt.setBigDecimal(3, new java.math.BigDecimal(quantityStr));

            // expiry_date는 비워도 되게 (null 허용)
            if (expiryDateStr != null && !expiryDateStr.trim().isEmpty()) {
                pstmt.setDate(4, java.sql.Date.valueOf(expiryDateStr)); // "YYYY-MM-DD" 형식
            } else {
                pstmt.setNull(4, java.sql.Types.DATE);
            }

            pstmt.setInt(5, qualityCode);
            pstmt.setInt(6, statusCode);

            int row = pstmt.executeUpdate();

            if (row > 0) {
%>
                <script>
                    alert('재고가 성공적으로 추가되었습니다.');
                    // 추가 후 냉장고 재고 페이지로 이동 (전체 보기)
                    location.href = 'fridge.jsp?storage=ALL';
                </script>
<%
            } else {
%>
                <script>
                    alert('재고 추가에 실패했습니다. 다시 시도해주세요.');
                    history.back();
                </script>
<%
            }

        } catch (Exception e) {
            e.printStackTrace();
%>
            <script>
                alert('재고 추가 중 오류가 발생했습니다.');
                history.back();
            </script>
<%
        } finally {
            try { if (pstmt != null) pstmt.close(); } catch (Exception ignore) {}
            try { if (conn != null) conn.close(); } catch (Exception ignore) {}
        }

        return; // POST 처리 끝났으니 여기서 JSP 렌더링 종료
    }

    // ★ 3. GET 요청일 때: 재고 추가 화면을 보여주기 위해
    //     ingredients(재료 목록)를 미리 조회해서 팝업에 표시
    List<Map<String, String>> ingredientList = new ArrayList<>();

    Connection conn2 = null;
    PreparedStatement pstmt2 = null;
    ResultSet rs2 = null;

    try {
        String url = "jdbc:mysql://localhost:3306/Fixy?serverTimezone=Asia/Seoul&characterEncoding=UTF-8";
        String dbUser = "root";
        String dbPass = "root";

        Class.forName("com.mysql.cj.jdbc.Driver");
        conn2 = DriverManager.getConnection(url, dbUser, dbPass);

        String sql =
            "SELECT ingredient_id, name, default_unit, storage_code " +
            "FROM ingredients " +
            "ORDER BY name ASC";

        pstmt2 = conn2.prepareStatement(sql);
        rs2 = pstmt2.executeQuery();

        while (rs2.next()) {
            Map<String, String> row = new HashMap<>();
            row.put("id", String.valueOf(rs2.getInt("ingredient_id")));
            row.put("name", rs2.getString("name"));
            row.put("unit", rs2.getString("default_unit"));
            row.put("storageCode", rs2.getString("storage_code"));  // 1/2/3
            ingredientList.add(row);
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs2 != null) rs2.close(); } catch (Exception ignore) {}
        try { if (pstmt2 != null) pstmt2.close(); } catch (Exception ignore) {}
        try { if (conn2 != null) conn2.close(); } catch (Exception ignore) {}
    }
%>

<!doctype html>
<html>
<head>
<meta charset="utf-8">
<title>FIXY</title>
<link href="../css/nav.css" rel="stylesheet" type="text/css">
<style type="text/css">
<style type="text/css">
@charset "utf-8";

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
    padding-bottom: 80px; /* 하단 네비 가리지 않게 */
}

/* 상단 네비 (nav.css 대체) */
.contaioner .topnav {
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

.topnav .top {
    display: grid;
    grid-template-columns: 40px 1fr 40px;
    align-items: center;
    height: 40px;
}

.topnav .text {
    text-align: center;
    font-size: 17px;
    font-weight: 500;
}

.topnav .left img,
.topnav .right img {
    display: block;
}
.title {
    margin-top: 90px;          /* 상단 네비 피해서 */
    padding: 0 20px;
    font-size: 20px;
    font-weight: 600;
}

table {
    width: 100%;
    border-collapse: separate;
    border-spacing: 0 14px;    /* 행 사이 간격 */
    padding: 10px 20px 0;
    box-sizing: border-box;
}

.label {
    display: block;
    font-size: 14px;
    font-weight: 500;
    margin-bottom: 6px;
}

/* 검색 박스 (재고 선택) */
.search-box {
    display: flex;
    align-items: center;
    justify-content: space-between;
    background: #FFFFFF;
    border-radius: 14px;
    padding: 8px 12px;
    box-shadow: 0 1px 3px rgba(0,0,0,0.15);
    box-sizing: border-box;
}

.search-input {
    border: none;
    outline: none;
    font-size: 14px;
    width: 100%;
    background: transparent;
}

.search-box .icons {
    display: flex;
    align-items: center;
    gap: 6px;
}

.icon24 {
    width: 24px;
    height: 24px;
}

/* 수량 영역 */
.quantity-row {
    display: flex;
    align-items: center;
    gap: 8px;
}

.quantity-row input[type="number"] {
    width: 90px;
    height: 38px;
    border-radius: 10px;
    border: 1px solid #CCCCCC;
    font-size: 15px;
    padding: 0 8px;
    box-sizing: border-box;
    background: #FFFFFF;
}

.qty-btn {
    width: 34px;
    height: 34px;
    border-radius: 50%;
    border: none;
    font-size: 20px;
    line-height: 1;
    background: #E5F3B0;
    cursor: pointer;
}

/* 날짜 입력 */
.date-two-row {
    display: flex;
    gap: 8px;
}

.date-input {
    flex: 1;
    height: 38px;
    border-radius: 10px;
    border: 1px solid #CCCCCC;
    font-size: 14px;
    padding: 0 8px;
    box-sizing: border-box;
    background: #FFFFFF;
}

/* 보관방법 버튼 */
.temp-buttons {
    display: flex;
    gap: 8px;
    flex-wrap: wrap;
}

.temp-btn {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    border-radius: 18px;
    border: 1px solid #CCCCCC;
    background: #FFFFFF;
    padding: 6px 10px;
    font-size: 13px;
    cursor: pointer;
}

.temp-btn img {
    display: block;
}

.temp-btn.active-storage {
    border-color: #B0CF4A;
    background: #D3F36B;
    font-weight: 600;
}

/* 저장 / 초기화 버튼 */
.action-buttons {
    margin-top: 20px;
    padding: 0 20px;
    display: flex;
    gap: 10px;
    box-sizing: border-box;
}

.action-btn {
    flex: 1;
    height: 42px;
    border-radius: 21px;
    border: none;
    font-size: 15px;
    cursor: pointer;
}

.save-btn {
    background: #D3F36B;
    font-weight: 600;
}

.reset-btn {
    background: #FFFFFF;
    border: 1px solid #CCCCCC;
}

/* 에러 텍스트 */
.error-text {
    color: #d9534f;
    font-size: 12px;
    margin-top: 4px;
}

/* 재료 선택 모달 */
#ingredient-modal {
    display: none;
    position: fixed;
    left: 0; top: 0;
    width: 100%; height: 100%;
    background: rgba(0,0,0,0.4);
    z-index: 2000;
}
#ingredient-modal-content {
    background: #fff;
    width: 80%;
    max-height: 70%;
    margin: 60px auto;
    padding: 16px;
    overflow-y: auto;
    border-radius: 10px;
    box-sizing: border-box;
}
#ingredient-search {
    width: 100%;
    box-sizing: border-box;
    margin-bottom: 8px;
    padding: 6px 8px;
    font-size: 13px;
}
#ingredient-table {
    border-collapse: collapse;
    width: 100%;
    font-size: 12px;
}
#ingredient-table th, #ingredient-table td {
    border: 1px solid #ddd;
    padding: 4px 6px;
}
#ingredient-table th {
    background: #f0f0f0;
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
}


.contaioner .bottom-nav .bottom {
    display: flex;
    align-items: center;
    height: 58px;
    gap: 18px;
    margin-top: 0px;
}

/* 수량/버튼 등은 기존 클래스에 맞춰 JS만 연결 */
</style>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>

<body>
<div class="contaioner">
	<div class="topnav">
	  <nav class="top">
	    <div class="left">
        	<img src="../images/topnav/back.svg" alt="" onclick="history.back()" style="cursor:pointer;"/>
		  </div>
    	<div class="text">내 냉장고</div>

    	<div class="right">
            <!-- 대시보드로 이동은 JSP 메인으로 맞춰주는 게 자연스러우면 index.jsp로 바꿔도 됨 -->
    		<a href="index.jsp"><img src="../images/topnav/homelogo.svg" width="28" height="28" alt=""/></a>
    	</div>
      </nav>
  	</div>
	
  <div class="title">새로운 재료 등록하기</div>
	
  <!-- ★ 폼 시작: POST로 lot_add.jsp에 전송 -->
  <form method="post" action="lot_add.jsp" onsubmit="return validateForm();">
  
    <!-- 재료 id 값 숨기기 -->
    <input type="hidden" name="ingredient_id" id="ingredient_id">
    <!-- 보관방법 / 품질 / 상태 hidden (UI는 간단하게) -->
    <input type="hidden" name="storage_code" id="storage_code" value="2">  <!-- 기본: 냉장(2) -->
    <input type="hidden" name="quality_code" id="quality_code" value="1">  <!-- 기본: 상(1) -->
    <input type="hidden" name="status_code" id="status_code" value="1">   <!-- 기본: 보유중(1) -->

	<table>
	<tr><td>
        <span class="label">재고 선택</span>

        <div class="search-box" onclick="openIngredientModal()">
            <!-- 실제로는 readonly로 재료 이름만 표시 -->
            <input type="text"
                   class="search-input"
                   id="ingredient_name_display"
                   placeholder="재고를 선택해 주세요."
                   readonly>

            <div class="icons">
                <img src="../images/consume/search.svg" class="icon24" alt="search">
                <img src="../images/consume/camera.svg" class="icon24" alt="camera"
     style="cursor:pointer;"
     onclick="location.href='qr_scan.jsp';">

            </div>
        </div>
        <div class="error-text" id="ingredient-error" style="display:none;">재료를 선택해주세요.</div>

    	</td>
<tr><td>
    <span class="label">재고 수량</span>
    <div class="quantity-row">
        <input type="number" id="quantity" name="quantity" value="1" min="1" max="99">
        <button type="button" class="qty-btn" onclick="decreaseQty()">-</button>
        <button type="button" class="qty-btn" onclick="increaseQty()">+</button>
    </div>
    <div class="error-text" id="quantity-error" style="display:none;">수량은 1 이상 99 이하로 입력해주세요.</div>
</td></tr>

	<tr><td>
        <span class="label">입고 날짜 / 유통 기한</span>
		<div class="date-two-row">
            <!-- receivedDate는 지금은 DB에 안 보내고 UI용으로만 사용 -->
            <input type="date" id="receivedDate" class="date-input">
            <!-- expiryDate는 실제로 expiry_date로 전송 -->
            <input type="date" id="expiryDate" name="expiry_date" class="date-input">
        </div>
		</td>
	</tr>
	<tr><td>
        <span class="label">보관방법</span>
		<div class="temp-buttons">
    		<button type="button" class="temp-btn" data-storage="2" onclick="setStorage(this)">
                <img src="../images/consume/s-chilled.svg" class="icon icon25">냉장
            </button>
			<button type="button" class="temp-btn" data-storage="3" onclick="setStorage(this)">
                <img src="../images/consume/s-freeze.svg" class="icon icon24">냉동
            </button>
			<button type="button" class="temp-btn" data-storage="1" onclick="setStorage(this)">
                <img src="../images/consume/s-other.svg" class="icon icon24">실온
            </button>
		</div>
		</td>
	</tr>
	</table>
	
	<div class="action-buttons">
    	<button class="action-btn save-btn" type="submit">재료 저장</button>
    	<button type="reset" class="action-btn reset-btn">초기화</button>
	</div>
  </form>
	
  	<div class="bottom-nav">
		<nav class="bottom">
  			<a href="index.jsp"><img src="../images/bottomnav/homeSelected.svg" alt=""/></a>
 			<a href="recipes_list.jsp"><img src="../images/bottomnav/recipe.svg" alt=""/></a>
  			<a href="product_list.jsp"><img src="../images/bottomnav/buy.svg" alt=""/></a>
  			<a href="story.html"><img src="../images/bottomnav/story.svg" alt=""/></a>
	  	</nav>
	</div>
</div>

<!-- ★ 재료 선택 팝업(모달) -->
<div id="ingredient-modal">
    <div id="ingredient-modal-content">
        <h3>재료 선택</h3>
        <p>검색어를 입력해서 재료를 찾을 수 있어요.</p>
        <input type="text" id="ingredient-search" placeholder="재료명 검색" onkeyup="filterIngredients()">

        <table id="ingredient-table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>재료명</th>
                    <th>단위</th>
                    <th>보관</th>
                    <th>선택</th>
                </tr>
            </thead>
            <tbody id="ingredient-table-body">
            <%
                for (Map<String, String> ing : ingredientList) {
                    String sc = ing.get("storageCode");
                    String scLabel = "실온";
                    if ("2".equals(sc)) scLabel = "냉장";
                    else if ("3".equals(sc)) scLabel = "냉동";
            %>
                <tr>
                    <td><%= ing.get("id") %></td>
                    <td><%= ing.get("name") %></td>
                    <td><%= ing.get("unit") %></td>
                    <td><%= scLabel %></td>
                    <td>
                        <button type="button"
                            onclick="selectIngredient('<%= ing.get("id") %>', '<%= ing.get("name") %>', '<%= sc %>')">
                            선택
                        </button>
                    </td>
                </tr>
            <%
                }
            %>
            </tbody>
        </table>

        <div style="margin-top:8px; text-align:right;">
            <button type="button" onclick="closeIngredientModal()">닫기</button>
        </div>
    </div>
</div>
	
<script>
function increaseQty() {
    let qty = document.getElementById("quantity");
    qty.value = Number(qty.value || 0) + 1;
}

function decreaseQty() {
    let qty = document.getElementById("quantity");
    let current = Number(qty.value || 0);
    if (current > 1) qty.value = current - 1;
}

// ★ 보관 버튼 클릭 시 hidden storage_code 변경 + 버튼 스타일 토글
function setStorage(btn) {
    var code = btn.getAttribute('data-storage');
    document.getElementById('storage_code').value = code;

    var all = document.querySelectorAll('.temp-btn');
    all.forEach(function(b){
        b.classList.remove('active-storage');
    });
    btn.classList.add('active-storage');
}

// 재료 선택 모달 열기/닫기
function openIngredientModal() {
    document.getElementById('ingredient-modal').style.display = 'block';
}
function closeIngredientModal() {
    document.getElementById('ingredient-modal').style.display = 'none';
}

// 재료 선택 시 값 채우기
function selectIngredient(id, name, storageCode) {
    document.getElementById('ingredient_id').value = id;
    document.getElementById('ingredient_name_display').value = name;
    document.getElementById('ingredient-error').style.display = 'none';

    // 재료 기본 보관코드로 자동 세팅(선택 사항)
    if (storageCode) {
        document.getElementById('storage_code').value = storageCode;
        // 보관 버튼 하이라이트도 같이 바꾸고 싶으면 여기서 토글 가능
    }

    closeIngredientModal();
}

// 재료 검색 (간단 필터)
function filterIngredients() {
    var keyword = document.getElementById('ingredient-search').value.toLowerCase();
    var tbody = document.getElementById('ingredient-table-body');
    var rows = tbody.getElementsByTagName('tr');

    for (var i = 0; i < rows.length; i++) {
        var nameCell = rows[i].getElementsByTagName('td')[1];
        if (!nameCell) continue;
        var text = nameCell.textContent || nameCell.innerText;
        if (text.toLowerCase().indexOf(keyword) !== -1) {
            rows[i].style.display = '';
        } else {
            rows[i].style.display = 'none';
        }
    }
}

// 수량 검증
function validateQuantity() {
    var qtyInput = document.getElementById('quantity');
    var error = document.getElementById('quantity-error');
    var value = qtyInput.value;

    if (!value) {
        error.style.display = 'block';
        error.textContent = '수량을 입력해주세요.';
        return false;
    }

    var num = Number(value);
    if (isNaN(num) || num <= 0 || num > 99) {
        error.style.display = 'block';
        error.textContent = '수량은 1 이상 99 이하로 입력해주세요.';
        return false;
    }

    error.style.display = 'none';
    return true;
}

// 재료 선택 검증
function validateIngredient() {
    var id = document.getElementById('ingredient_id').value;
    var error = document.getElementById('ingredient-error');

    if (!id) {
        error.style.display = 'block';
        error.textContent = '재료를 선택해주세요.';
        return false;
    }

    error.style.display = 'none';
    return true;
}

// 폼 전체 검증
function validateForm() {
    var ok1 = validateIngredient();
    var ok2 = validateQuantity();
    return ok1 && ok2;
}

// blur 시 자동 검증
document.addEventListener('DOMContentLoaded', function() {
    var qtyInput = document.getElementById('quantity');
    if (qtyInput) {
        qtyInput.addEventListener('blur', validateQuantity);
    }
});
</script>
	
</body>
</html>
