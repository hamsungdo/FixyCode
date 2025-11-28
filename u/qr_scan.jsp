<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>QR 코드 스캔 (카메라 + 이미지)</title>

    <!-- html5-qrcode 라이브러리 -->
    <script src="https://unpkg.com/html5-qrcode" type="text/javascript"></script>

    <style>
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
        padding-bottom: 80px; /* 하단 네비 피해서 */
        box-sizing: border-box;
    }

    /* 상단 네비 */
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
        z-index: 999;
    }

    .contaioner .bottom-nav .bottom {
        display: flex;
        align-items: center;
        height: 58px;
        gap: 18px;
        margin-top: 0;
    }

    /* 메인 내용 영역 */
    .page-wrapper {
        padding: 90px 20px 0; /* 상단바 아래에서 시작 */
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
        line-height: 1.5;
        margin-bottom: 14px;
    }

    .back-link {
        display: inline-block;
        font-size: 13px;
        color: #333;
        margin-bottom: 12px;
        text-decoration: none;
    }

    .qr-card {
        background-color: #FFFFFF;
        border-radius: 16px;
        padding: 14px 16px 16px;
        box-shadow: 0 1px 4px rgba(0,0,0,0.15);
        box-sizing: border-box;
        margin-bottom: 16px;
    }

    .section-title {
        font-weight: 600;
        font-size: 14px;
        margin-bottom: 4px;
    }

    .section-desc {
        font-size: 12px;
        color: #666;
        margin-bottom: 8px;
    }

    #reader {
        width: 100%;
        max-width: 320px;
        margin: 0 auto;
        border-radius: 10px;
        overflow: hidden;
        background: #000;
    }

    .btn-row {
        margin-top: 10px;
        display: flex;
        gap: 8px;
        justify-content: center;
    }

    .btn-row button {
        flex: 1;
        max-width: 140px;
        height: 34px;
        border-radius: 18px;
        border: none;
        font-size: 13px;
        cursor: pointer;
    }

    #btn-start {
        background: #D3F36B;
        font-weight: 600;
    }

    #btn-stop {
        background: #FFFFFF;
        border: 1px solid #CCCCCC;
    }

    .file-input-area {
        margin-top: 8px;
        display: flex;
        justify-content: center;
    }

    .file-input-area input[type="file"] {
        font-size: 12px;
    }

    .log {
        margin-top: 10px;
        font-size: 11px;
        color: #666;
        white-space: pre-wrap;
        background: #F5F5F5;
        border-radius: 8px;
        padding: 8px;
        box-sizing: border-box;
    }
    </style>
</head>
<body>

<div class="contaioner">
    <!-- 상단 네비 -->
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <img src="../images/topnav/back.svg" alt="뒤로가기" onclick="history.back()" style="cursor:pointer;"/>
            </div>
            <div class="text">QR 스캔</div>
            <div class="right">
                <a href="index.jsp">
                    <img src="../images/topnav/homelogo.svg" width="28" height="28" alt="홈으로"/>
                </a>
            </div>
        </nav>
    </div>

    <!-- 메인 콘텐츠 -->
    <div class="page-wrapper">
        <div class="page-title">QR 코드로 재고 추가하기</div>
        <p class="page-desc">
            카메라로 바로 스캔하거나, 사진 파일을 선택해서 QR 코드를 인식할 수 있어요.<br>
            스캔에 성공하면 자동으로 다음 단계로 이동합니다.
        </p>

        <a href="fridge.jsp?storage=ALL" class="back-link">← 냉장고 재고 보기로 돌아가기</a>

        <!-- ① 카메라 스캔 -->
        <div class="qr-card">
            <div class="section-title">① 카메라로 스캔</div>
            <p class="section-desc">휴대폰/노트북 카메라를 이용해 QR 코드를 직접 비춰주세요.</p>
            <div id="reader"></div>
            <div class="btn-row">
                <button type="button" id="btn-start">카메라 스캔 시작</button>
                <button type="button" id="btn-stop">카메라 정지</button>
            </div>
        </div>

        <!-- ② 이미지 파일 스캔 -->
        <div class="qr-card">
            <div class="section-title">② 이미지 파일에서 스캔</div>
            <p class="section-desc">갤러리나 캡처 이미지에 있는 QR 코드를 불러와서 인식할 수 있어요.</p>
            <div class="file-input-area">
                <input type="file" id="qr-file" accept="image/*">
            </div>
        </div>

        <div id="log" class="log"></div>
    </div>

    <!-- 하단 네비 -->
    <div class="bottom-nav">
        <nav class="bottom">
            <a href="index.jsp"><img src="../images/bottomnav/homeSelected.svg" alt=""/></a>
            <a href="recipe_list.jsp"><img src="../images/bottomnav/recipe.svg" alt=""/></a>
            <a href="store.html"><img src="../images/bottomnav/buy.svg" alt=""/></a>
            <a href="story.html"><img src="../images/bottomnav/story.svg" alt=""/></a>
        </nav>
    </div>
</div>

<script>
    // 공통 로그 출력 함수
    function appendLog(msg) {
        const logEl = document.getElementById("log");
        logEl.textContent += msg + "\n";
    }

    // 스캔 성공 시 공통 처리: 다음 페이지로 이동
    function handleScanSuccess(decodedText) {
        console.log("스캔 성공:", decodedText);
        appendLog("스캔 성공: " + decodedText);

        // ✅ 스캔된 QR 내용을 qr_result.jsp로 넘김
        window.location.href = "qr_result.jsp?code=" + encodeURIComponent(decodedText);
    }

    // 카메라 스캔 실패 콜백 (여기서는 무시)
    function handleScanFailure(error) {
        // console.warn("스캔 실패:", error);
    }

    // Html5Qrcode 인스턴스 생성
    const html5QrCode = new Html5Qrcode("reader");
    let isCameraRunning = false;  // 카메라 상태 플래그

    // ① 카메라 스캔 시작 버튼
    document.getElementById("btn-start").addEventListener("click", function () {
        if (isCameraRunning) {
            appendLog("카메라가 이미 실행 중입니다.");
            return;
        }

        const config = { fps: 10, qrbox: 250 };

        html5QrCode.start(
            { facingMode: "environment" }, // 가능하면 후면 카메라
            config,
            function (decodedText, decodedResult) {
                // 카메라로 스캔 성공한 경우
                handleScanSuccess(decodedText);
            },
            handleScanFailure
        ).then(() => {
            isCameraRunning = true;
            appendLog("카메라 스캔을 시작했습니다.");
        }).catch(err => {
            console.error("카메라 시작 실패:", err);
            alert("카메라를 시작할 수 없습니다. (https 또는 localhost 환경인지 확인해주세요)");
        });
    });

    // ② 카메라 정지 버튼
    document.getElementById("btn-stop").addEventListener("click", function () {
        if (!isCameraRunning) {
            appendLog("이미 카메라가 정지 상태입니다.");
            return;
        }
        html5QrCode.stop().then(() => {
            isCameraRunning = false;
            appendLog("카메라를 정지했습니다.");
        }).catch(err => {
            console.error("카메라 정지 실패:", err);
        });
    });

    // ③ 이미지 파일에서 스캔
    document.getElementById("qr-file").addEventListener("change", function (event) {
        const file = event.target.files[0];
        if (!file) {
            return;
        }

        // 파일 스캔 전에 카메라가 돌고 있다면 잠시 정지
        const stopCameraIfNeeded = isCameraRunning
            ? html5QrCode.stop().then(() => { isCameraRunning = false; })
            : Promise.resolve();

        stopCameraIfNeeded.then(() => {
            appendLog("이미지에서 QR 코드 인식 중...");

            // 이미지 파일에서 스캔
            html5QrCode.scanFile(file, true)
                .then(decodedText => {
                    handleScanSuccess(decodedText);
                })
                .catch(err => {
                    console.error("이미지 스캔 실패:", err);
                    appendLog("이미지에서 QR 코드를 찾지 못했습니다. 다른 이미지를 시도해보세요.");
                });
        });
    });
</script>

</body>
</html>
