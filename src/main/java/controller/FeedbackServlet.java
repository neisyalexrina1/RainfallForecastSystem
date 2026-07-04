package controller;

import dao.UserFeedbackDAO;
import model.UserFeedback;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

/**
 * FeedbackServlet — Handles User-to-Admin feedback messages.
 *
 * GET  /UserFeedbackServlet?action=list    → show user's own feedback + submit form
 * GET  /UserFeedbackServlet?action=delete&id=X → delete own feedback
 * POST /UserFeedbackServlet                → submit new feedback
 */
@WebServlet("/UserFeedbackServlet")
public class FeedbackServlet extends HttpServlet {

    private final UserFeedbackDAO dao = new UserFeedbackDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "delete": {
                try {
                    int id = Integer.parseInt(request.getParameter("id"));
                    UserFeedback fb = dao.findById(id);
                    // Only allow deleting own feedback (unless admin)
                    if (fb != null && (fb.getUserID() == user.getUserID() || "Admin".equals(user.getRole()))) {
                        dao.delete(id);
                        session.setAttribute("feedbackSuccess", "Đã xoá feedback thành công.");
                    } else {
                        session.setAttribute("feedbackError", "Không có quyền xoá feedback này.");
                    }
                } catch (Exception e) {
                    session.setAttribute("feedbackError", "Lỗi xoá: " + e.getMessage());
                }
                response.sendRedirect("UserFeedbackServlet?action=list");
                return;
            }
            default: {
                // list action
                List<UserFeedback> myFeedback = dao.getByUser(user.getUserID());
                request.setAttribute("myFeedback", myFeedback);
                request.getRequestDispatcher("feedback.jsp").forward(request, response);
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String category = request.getParameter("category");
        String subject  = request.getParameter("subject");
        String content  = request.getParameter("content");

        // Validation
        if (subject == null || subject.trim().isEmpty()
                || content == null || content.trim().isEmpty()) {
            session.setAttribute("feedbackError", "Vui lòng điền đầy đủ Subject và Nội dung.");
            response.sendRedirect("UserFeedbackServlet?action=list");
            return;
        }

        UserFeedback fb = new UserFeedback();
        fb.setUserID(user.getUserID());
        fb.setCategory(category != null && !category.trim().isEmpty() ? category.trim() : "General");
        fb.setSubject(subject.trim());
        fb.setContent(content.trim());
        fb.setStatus("New");

        if (dao.save(fb)) {
            session.setAttribute("feedbackSuccess", "Feedback của bạn đã được gửi thành công! Chúng tôi sẽ phản hồi sớm.");
        } else {
            session.setAttribute("feedbackError", "Có lỗi xảy ra khi gửi feedback. Vui lòng thử lại sau.");
        }

        response.sendRedirect("UserFeedbackServlet?action=list");
    }
}
