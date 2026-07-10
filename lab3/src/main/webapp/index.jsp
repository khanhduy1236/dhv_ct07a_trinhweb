<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="model.Record" %>
<%@ page import="dao.*" %>
<%@ page import="model.User" %>
<%
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null) {
        request.getRequestDispatcher("login.jsp").forward(request, response);
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý sinh viên - Lab 3</title>
    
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
            --success-hover: #059669;
            --danger: #ef4444;
            --danger-hover: #dc2626;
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
            padding-bottom: 50px;
            overflow-x: hidden;
        }

        /* Top Header Navbar */
        .navbar {
            background: rgba(15, 23, 42, 0.6);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border-bottom: 1px solid var(--border-color);
            padding: 16px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 10;
        }

        .navbar-brand h2 {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.5rem;
            font-weight: 700;
            background: linear-gradient(to right, #818cf8, #c084fc);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .user-profile {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .user-info {
            font-size: 0.9rem;
        }

        .user-name {
            font-weight: 600;
            color: #c084fc;
        }

        .btn-logout {
            background: rgba(239, 68, 68, 0.1);
            border: 1px solid rgba(239, 68, 68, 0.2);
            color: #f87171;
            padding: 6px 16px;
            border-radius: 8px;
            font-size: 0.85rem;
            font-weight: 500;
            text-decoration: none;
            transition: all 0.3s;
        }

        .btn-logout:hover {
            background: #ef4444;
            color: #ffffff;
            box-shadow: 0 4px 12px rgba(239, 68, 68, 0.2);
        }

        /* Dashboard Layout */
        .dashboard-container {
            max-width: 1280px;
            margin: 40px auto;
            padding: 0 24px;
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 32px;
        }

        @media (max-width: 1024px) {
            .dashboard-container {
                grid-template-columns: 1fr;
            }
        }

        /* Cards styling */
        .card {
            background: var(--card-bg);
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .card-title {
            font-family: 'Plus Jakarta Sans', sans-serif;
            font-size: 1.25rem;
            font-weight: 600;
            margin-bottom: 24px;
            color: #e2e8f0;
            border-left: 4px solid #a855f7;
            padding-left: 10px;
            line-height: 1.2;
        }

        /* Form Controls */
        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            font-size: 0.85rem;
            font-weight: 500;
            color: var(--text-muted);
            margin-bottom: 8px;
        }

        .form-group input {
            width: 100%;
            height: 42px;
            background: rgba(15, 23, 42, 0.5);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 10px;
            padding: 0 16px;
            color: var(--text-main);
            font-size: 0.9rem;
            font-family: inherit;
            transition: all 0.3s;
        }

        .form-group input:focus {
            outline: none;
            border-color: #a855f7;
            box-shadow: var(--focus-shadow);
            background: rgba(15, 23, 42, 0.7);
        }

        .btn-submit {
            width: 100%;
            height: 42px;
            background: var(--primary);
            border: none;
            border-radius: 10px;
            color: #ffffff;
            font-family: inherit;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 4px 12px rgba(99, 102, 241, 0.25);
        }

        .btn-submit:hover {
            background: var(--primary-hover);
            transform: translateY(-1px);
            box-shadow: 0 6px 16px rgba(168, 85, 247, 0.35);
        }

        /* Table design */
        .table-responsive {
            overflow-x: auto;
            width: 100%;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

        th {
            background: rgba(15, 23, 42, 0.4);
            color: var(--text-muted);
            font-weight: 600;
            font-size: 0.85rem;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            padding: 14px 16px;
            border-bottom: 2px solid rgba(255, 255, 255, 0.08);
        }

        td {
            padding: 14px 16px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            font-size: 0.925rem;
            color: #e2e8f0;
        }

        tr:hover td {
            background: rgba(255, 255, 255, 0.02);
            color: #ffffff;
        }

        /* Action buttons */
        .action-links {
            display: flex;
            gap: 10px;
        }

        .btn-action {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 0.8rem;
            font-weight: 500;
            text-decoration: none;
            transition: all 0.2s;
        }

        .btn-edit {
            background: rgba(16, 185, 129, 0.1);
            color: #34d399;
            border: 1px solid rgba(16, 185, 129, 0.2);
        }

        .btn-edit:hover {
            background: var(--success);
            color: white;
            box-shadow: 0 4px 10px rgba(16, 185, 129, 0.2);
        }

        .btn-delete {
            background: rgba(239, 68, 68, 0.1);
            color: #f87171;
            border: 1px solid rgba(239, 68, 68, 0.2);
        }

        .btn-delete:hover {
            background: var(--danger);
            color: white;
            box-shadow: 0 4px 10px rgba(239, 68, 68, 0.2);
        }

        /* Empty state styling */
        .empty-state {
            text-align: center;
            padding: 40px 0;
            color: var(--text-muted);
            font-size: 0.95rem;
        }
    </style>
</head>
<body>

    <!-- Header Navbar -->
    <div class="navbar">
        <div class="navbar-brand">
            <h2>Hệ thống quản lý sinh viên</h2>
        </div>
        <div class="user-profile">
            <div class="user-info">
                <span>Tài khoản: </span>
                <span class="user-name"><%= loggedUser.getUsername() %></span>
            </div>
            <a href="login.jsp?action=logout" class="btn-logout">Đăng xuất</a>
        </div>
    </div>

    <!-- Main Container -->
    <div class="dashboard-container">
        
        <!-- Left Column: Form -->
        <div class="card">
            <h3 class="card-title">Đăng ký sinh viên</h3>
            
            <form id="register_form" action="student" method="post">
                <div class="form-group">
                    <label for="sname">Tên sinh viên (Student name)</label>
                    <input id="sname" name="sname" placeholder="Nhập tên sinh viên..." required />
                </div>

                <div class="form-group">
                    <label for="course">Khóa học (Course)</label>
                    <input id="course" name="course" placeholder="Nhập tên khóa học..." required />
                </div>

                <div class="form-group">
                    <label for="fee">Học phí (Fee)</label>
                    <input id="fee" name="fee" type="number" placeholder="Nhập học phí..." required min="0" />
                </div>

                <button type="submit" class="btn-submit">Đăng ký</button>
            </form>
        </div>

        <!-- Right Column: Student List -->
        <div class="card">
            <h3 class="card-title">Danh sách sinh viên</h3>
            
            <div class="table-responsive">
                <table>
                    <thead>
                        <tr>
                            <th>Tên sinh viên</th>
                            <th>Khóa học</th>
                            <th>Học phí</th>
                            <th style="text-align: center;">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            RecordDAO dao = new RecordDAO();
                            List<Record> list = dao.getAllRecords();

                            if (list != null && !list.isEmpty()) {
                                for (Record p : list) {
                        %>
                            <tr>
                                <td><%= p.GetStname() %></td>
                                <td><%= p.GetCourse() %></td>
                                <td style="font-weight: 500; color: #818cf8;"><%= String.format("%,d VNĐ", p.GetFee()) %></td>
                                <td style="width: 160px;">
                                    <div class="action-links">
                                        <a href="edit.jsp?id=<%= p.GetId() %>" class="btn-action btn-edit">Sửa</a>
                                        <a href="delete?id=<%= p.GetId() %>" class="btn-action btn-delete" onclick="return confirm('Bạn có chắc chắn muốn xóa sinh viên <%= p.GetStname() %>?');">Xóa</a>
                                    </div>
                                </td>
                            </tr>
                        <% 
                                }
                            } else {
                        %>
                            <tr>
                                <td colspan="4" class="empty-state">Chưa có sinh viên nào đăng ký.</td>
                            </tr>
                        <% 
                            } 
                        %>
                    </tbody>
                </table>
            </div>
        </div>

    </div>

</body>
</html>