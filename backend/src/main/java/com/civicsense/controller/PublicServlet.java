package com.civicsense.controller;

import com.civicsense.service.ComplaintService;
import com.civicsense.dao.UserDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet(urlPatterns = {"/public/map", "/public/track", "/public/leaderboard"})
public class PublicServlet extends HttpServlet {

    private ComplaintService complaintService;
    private UserDAO userDAO;

    @Override
    public void init() {
        complaintService = (ComplaintService) getServletContext().getAttribute("complaintService");
        userDAO          = (UserDAO)          getServletContext().getAttribute("userDAO");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String path = req.getServletPath();

        switch (path) {
            case "/public/map": req.getRequestDispatcher("/pages/public/map.jsp").forward(req, resp); break;

            case "/public/leaderboard": {
                req.setAttribute("leaderboard", userDAO.getLeaderboard(50));
                req.getRequestDispatcher("/pages/public/leaderboard.jsp").forward(req, resp);
                break;
            }

            case "/public/track": {
                String id = req.getParameter("id");
                if (id != null && !id.trim().isEmpty()) {
                    complaintService.getByComplaintId(id.trim().toUpperCase())
                        .ifPresent(c -> req.setAttribute("complaint", c));
                }
                req.getRequestDispatcher("/pages/public/track.jsp").forward(req, resp);
                break;
            }

            default: resp.sendError(404); break;
        }
    }
}
