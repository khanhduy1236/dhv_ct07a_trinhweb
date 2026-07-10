<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.Record" %>
<%@ page import="dao.RecordDAO" %>
<%@ page import="model.User" %>

<%
    // Kiểm tra đăng nhập
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null) {
        request.getRequestDispatcher("login.jsp").forward(request, response);
        return;
    }

    int id = Integer.parseInt(request.getParameter("id"));
    RecordDAO dao = new RecordDAO();
    Record r = dao.getRecordById(id);
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cập nhật sinh viên - Lab 3</title>
    
    <!-- Load Google Font Inter & Plus Jakarta Sans -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Plus+Jakarta+Sans:wght@500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --bg-gradient: linear-gradient(135deg, #0f172a 0%, #1e1b4b 50%, #111827 100%);
            --card-bg: rgba(30, 41, 59, 0.45);
            --primary: linear-gradient(135deg, #6366f1 0%, #a855f7 100%);
            --primary-hover: linear-gradient(135deg, #4f46e5 0%, #9333ea 100%);
            --text-main: #f8fafc;
            --text-muted: #94a3b8;
            --border-color: rgba(255, 255, 255, 0.08);
            --focus-shadow: 0 0 0 3px rgba(168, 85, 247, 0.4);
            
            --success: #10b981;
            --danger: #ef4444;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: var(--bg-gradient);
            color: var(--text-main);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            overflow-x: hidden;
        }

        /* Abstract glowing blobs for premium feel */
        .glow-blob {
            position: absolute;
            width: 300px;
            height: 300px;
            border-radius: 50%;
            background: radial-gradient(circle, rgba(168, 85, 247, 0.12) 0%, rgba(0,0,0,0) 70%);
            filter: blur(40px);
            z-index: 0;
            pointer-events: none;
        }
        .blob-1 { top: 10%; left: 25%; }
        .blob-2 { bottom: 10%; right: 25%; }

        .container {
            position: relative;
            z-index: 1;
            width: 100%;
            max-width: 480px;
        }

        .card {
            background: var(--card-bg);
            backdrop-filter: blur(16px);
            -webkit-backdrop-filter: blur(16px);
            border: 1px solid var(--border-color);
            border-radius: 24px;
            padding: 40px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.3), 
                        inset 0 1px 0 rgba(255, 255, 255, 0.1);
        }

        .card-title {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            font-weight: 700;
            background: linear-gradient(to right, #e0e7ff, #c084fc);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 30px;
            text-align: center;
        }

        /* Form Controls */
        .form-group {
            margin-bottom: 24px;
        }

        .form-group label {
            display: block;
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--text-muted);
            margin-bottom: 8px;
        }

        .form-group input {
            width: 100%;
            height: 46px;
            background: rgba(15, 23, 42, 0.6);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            padding: 0 16px;
            color: var(--text-main);
            font-size: 0.95rem;
            font-family: inherit;
            transition: all 0.3s;
        }

        .form-group input:focus {
            outline: none;
            border-color: #a855f7;
            box-shadow: var(--focus-shadow);
            background: rgba(15, 23, 42, 0.8);
        }

        /* Buttons Layout */
        .button-group {
            display: flex;
            gap: 16px;
            margin-top: 30px;
        }

        .btn {
            flex: 1;
            height: 46px;
            border-radius: 12px;
            font-family: inherit;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: all 0.3s;
        }

        .btn-save {
            background: var(--primary);
            border: none;
            color: #ffffff;
            box-shadow: 0 4px 12px rgba(99, 102, 241, 0.3);
        }

        .btn-save:hover {
            background: var(--primary-hover);
            transform: translateY(-1.5px);
            box-shadow: 0 6px 18px rgba(168, 85, 247, 0.4);
        }

        .btn-cancel {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            color: #e2e8f0;
        }

        .btn-cancel:hover {
            background: rgba(255, 255, 255, 0.1);
            color: #ffffff;
            transform: translateY(-1.5px);
        }

        .error-state {
            text-align: center;
            color: var(--danger);
            font-weight: 500;
            padding: 20px 0;
        }
    </style>
</head>
<body>

    <div class="glow-blob blob-1"></div>
    <div class="glow-blob blob-2"></div>

    <div class="container">
        <div class="card">
            <h1 class="card-title">Cập nhật thông tin</h1>

            <% if (r == null) { %>
                <div class="error-state">
                    <p>Không tìm thấy thông tin sinh viên tương ứng.</p>
                    <a href="index.jsp" class="btn btn-cancel" style="margin-top: 20px; width: 100%;">Quay lại trang chủ</a>
                </div>
            <% } else { %>

                <form action="update" method="post">
                    <input type="hidden" name="id" value="<%= r.GetId() %>"/>

                    <div class="form-group">
                        <label for="sname">Tên sinh viên (Student name)</label>
                        <input id="sname" name="sname" value="<%= r.GetStname() %>" required />
                    </div>

                    <div class="form-group">
                        <label for="course">Khóa học (Course)</label>
                        <input id="course" name="course" value="<%= r.GetCourse() %>" required />
                    </div>

                    <div class="form-group">
                        <label for="fee">Học phí (Fee)</label>
                        <input id="fee" name="fee" type="number" value="<%= r.GetFee() %>" required min="0" />
                    </div>

                    <div class="button-group">
                        <button type="submit" class="btn btn-save">Lưu thay đổi</button>
                        <a href="index.jsp" class="btn btn-cancel">Hủy</a>
                    </div>
                </form>

            <% } %>

        </div>
    </div>

</body>
</html>