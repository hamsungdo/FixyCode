<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>로그인</title>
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
            box-sizing: border-box;
            padding-bottom: 80px; /* 혹시 아래 뭔가 추가해도 안 가려지게 */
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
            padding: 6px 20px;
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
            font-size: 16px;
            font-weight: 500;
        }

        .topnav .left,
        .topnav .right {
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* 페이지 내용 래퍼 */
        .page-wrapper {
            padding: 90px 20px 0; /* 상단 네비 피해서 시작 */
            box-sizing: border-box;
        }

        .page-title {
            font-size: 22px;
            font-weight: 700;
            margin-bottom: 6px;
        }

        .page-desc {
            font-size: 13px;
            color: #555;
            margin-bottom: 18px;
        }

        /* 로그인 카드 */
        .login-card {
            background-color: #FFFFFF;
            border-radius: 16px;
            padding: 20px 18px 18px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.12);
            box-sizing: border-box;
        }

        .login-card h3 {
            margin: 0 0 12px;
            font-size: 16px;
            font-weight: 600;
        }

        .form-group {
            margin-bottom: 12px;
        }

        .form-group label {
            display: block;
            font-size: 13px;
            margin-bottom: 4px;
        }

        .form-group input {
            width: 100%;
            height: 36px;
            border-radius: 18px;
            border: 1px solid #CCCCCC;
            padding: 0 12px;
            font-size: 13px;
            box-sizing: border-box;
            background: #FFFFFF;
        }

        .form-group input:focus {
            outline: none;
            border-color: #D3F36B;
            box-shadow: 0 0 0 2px rgba(211,243,107,0.4);
        }

        .login-button-wrap {
            margin-top: 16px;
        }

        .login-button-wrap button {
            width: 100%;
            height: 40px;
            border-radius: 20px;
            border: none;
            background: #D3F36B;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            box-shadow: 0 2px 6px rgba(0,0,0,0.18);
        }

        .login-button-wrap button:active {
            transform: translateY(1px);
            box-shadow: 0 1px 3px rgba(0,0,0,0.18);
        }

        .signup-link-wrap {
            margin-top: 14px;
            font-size: 12px;
            text-align: center;
            color: #555;
        }

        .signup-link-wrap a {
            color: #3B5B1A;
            text-decoration: none;
            font-weight: 600;
        }

        .signup-link-wrap a:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>

<div class="contaioner">
    <!-- 상단 네비 -->
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <!-- 로그인은 첫 화면일 수 있으니 back 아이콘은 빼두고 비워둠 -->
            </div>
            <div class="text">FIXY 로그인</div>
            <div class="right">
                <!-- 필요하면 나중에 로고나 아이콘 넣기 -->
            </div>
        </nav>
    </div>

    <!-- 본문 -->
    <div class="page-wrapper">
        <div class="page-title">안녕하세요 👋</div>
        <p class="page-desc">
            내 냉장고 관리는 <strong>FIXY</strong>에서 시작해요.<br>
            아이디와 비밀번호를 입력해 로그인해주세요.
        </p>

        <div class="login-card">
            <h3>로그인</h3>

            <form action="login_process.jsp" method="post">
                <div class="form-group">
                    <label for="login_id">아이디</label>
                    <input type="text" id="login_id" name="login_id" required />
                </div>

                <div class="form-group">
                    <label for="password">비밀번호</label>
                    <input type="password" id="password" name="password" required />
                </div>

                <div class="login-button-wrap">
                    <button type="submit">로그인</button>
                </div>
            </form>

            <div class="signup-link-wrap">
                아직 회원이 아니신가요?
                <a href="signup.jsp">회원가입 하기</a>
            </div>
        </div>
    </div>
</div>

</body>
</html>
