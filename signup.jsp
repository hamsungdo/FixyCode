<%@ page contentType="text/html; charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <title>회원가입</title>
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
            padding-bottom: 80px;
        }

        /* 상단 네비 */
        .topnav {
            position: fixed;
            top: 0;
            left: 50%;
            transform: translateX(-50%);
            width: 393px;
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

        .topnav .left, .topnav .right {
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* 페이지 내용 */
        .page-wrapper {
            padding: 90px 20px 0;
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

        /* 카드 스타일 */
        .signup-card {
            background-color: #FFFFFF;
            border-radius: 16px;
            padding: 20px 18px 18px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.12);
            box-sizing: border-box;
        }

        .signup-card h3 {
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
        }

        .form-group input:focus {
            outline: none;
            border-color: #D3F36B;
            box-shadow: 0 0 0 2px rgba(211,243,107,0.4);
        }

        /* 버튼 */
        .signup-button-wrap {
            margin-top: 16px;
        }

        .signup-button-wrap button {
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

        .signup-button-wrap button:active {
            transform: translateY(1px);
            box-shadow: 0 1px 3px rgba(0,0,0,0.18);
        }

        .login-link-wrap {
            margin-top: 14px;
            font-size: 12px;
            text-align: center;
            color: #555;
        }

        .login-link-wrap a {
            color: #3B5B1A;
            text-decoration: none;
            font-weight: 600;
        }

        .login-link-wrap a:hover {
            text-decoration: underline;
        }
    </style>
</head>

<body>
<div class="contaioner">

    <!-- ⬆ 상단 네비 -->
    <div class="topnav">
        <nav class="top">
            <div class="left">
                <img src="images/topnav/back.svg"
                     onclick="history.back()" style="cursor:pointer;" />
            </div>

            <div class="text">회원가입</div>

            <div class="right"></div>
        </nav>
    </div>

    <!-- 📄 회원가입 카드 -->
    <div class="page-wrapper">
        <div class="page-title">환영합니다 👋</div>
        <p class="page-desc">간단한 정보를 입력하고 FIXY의 모든 기능을 이용해보세요.</p>

        <div class="signup-card">
            <h3>회원가입</h3>

            <form action="signup_process.jsp" method="post">

                <div class="form-group">
                    <label>아이디(로그인 ID)</label>
                    <input type="text" name="login_id" required />
                </div>

                <div class="form-group">
                    <label>비밀번호</label>
                    <input type="password" name="password" required />
                </div>

                <div class="form-group">
                    <label>닉네임</label>
                    <input type="text" name="name" required />
                </div>

                <input type="hidden" name="role_id" value="3" />

                <div class="signup-button-wrap">
                    <button type="submit">회원가입 완료</button>
                </div>
            </form>

            <div class="login-link-wrap">
                이미 계정이 있으신가요?
                <a href="login.jsp">로그인 하러가기</a>
            </div>
        </div>
    </div>

</div>
</body>
</html>
