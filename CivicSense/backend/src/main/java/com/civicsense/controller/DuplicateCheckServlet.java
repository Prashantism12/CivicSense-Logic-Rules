package com.civicsense.controller;

import com.civicsense.service.ComplaintService;
import com.google.gson.Gson;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/api/complaints/check-duplicate")
public class DuplicateCheckServlet extends HttpServlet {

    private ComplaintService complaintService;
    private final Gson gson = new Gson();

    @Override
    public void init() {
        complaintService = (ComplaintService) getServletContext().getAttribute("complaintService");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-cache");

        String title = req.getParameter("title");
        String latStr = req.getParameter("lat");
        String lngStr = req.getParameter("lng");

        Double lat = null, lng = null;
        try {
            if (latStr != null) lat = Double.parseDouble(latStr);
            if (lngStr != null) lng = Double.parseDouble(lngStr);
        } catch (NumberFormatException ignored) {}

        Map<String, Object> result = new HashMap<>();
        try {
            ComplaintService.DuplicateResult dup = complaintService.checkDuplicate(title, lat, lng);
            result.put("isDuplicate",    dup.isDuplicate);
            result.put("complaintId",    dup.complaintId);
            result.put("existingTitle",  dup.existingTitle);
            result.put("similarity",     Math.round(dup.similarity * 100));
            result.put("status",         dup.status);
            result.put("daysAgo",        0); // TODO: compute from createdAt
            result.put("distance",       0); // TODO: compute from coords
        } catch (Exception e) {
            result.put("isDuplicate", false);
            result.put("error", e.getMessage());
        }

        resp.getWriter().write(gson.toJson(result));
    }
}
