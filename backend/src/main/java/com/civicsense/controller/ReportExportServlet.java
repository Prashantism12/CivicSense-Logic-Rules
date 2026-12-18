package com.civicsense.controller;

import com.civicsense.dao.ComplaintDAO;
import com.civicsense.model.Complaint;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

@WebServlet("/admin/reports/export")
public class ReportExportServlet extends HttpServlet {

    private ComplaintDAO complaintDAO;
    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("dd-MMM-yyyy HH:mm");

    @Override
    public void init() {
        complaintDAO = (ComplaintDAO) getServletContext().getAttribute("cDAO");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String format = req.getParameter("format");
        String statusParam = req.getParameter("status");

        Complaint.Status status = null;
        try { if (statusParam != null) status = Complaint.Status.valueOf(statusParam); } catch (Exception ignored) {}

        List<Complaint> complaints;
        try {
            complaints = status != null
                ? complaintDAO.findByStatus(status)
                : complaintDAO.findAll(1, 5000);
        } catch (Exception e) {
            resp.sendError(500, "Failed to load data: " + e.getMessage());
            return;
        }

        if ("pdf".equalsIgnoreCase(format)) {
            exportHTML(resp, complaints, status);
        } else {
            exportCSV(resp, complaints);
        }
    }

    private void exportCSV(HttpServletResponse resp, List<Complaint> list) throws IOException {
        resp.setContentType("text/csv;charset=UTF-8");
        resp.setHeader("Content-Disposition", "attachment; filename=civicsense_complaints_" + System.currentTimeMillis() + ".csv");

        PrintWriter w = resp.getWriter();
        w.println("Complaint ID,Title,Category,Priority,Status,Ward,Zone,Location,Department,Officer,Created At,Resolved At,Support Count");

        for (Complaint c : list) {
            w.printf("%s,\"%s\",%s,%s,%s,%s,%s,\"%s\",%s,%s,%s,%s,%d%n",
                safe(c.getComplaintId()),
                safe(c.getTitle()),
                c.getCategory(),
                c.getPriority(),
                c.getStatus(),
                safe(c.getWard()),
                safe(c.getZone()),
                safe(c.getLocation()),
                c.getDepartment() != null ? c.getDepartment().getName() : "",
                c.getAssignedEmployee() != null ? c.getAssignedEmployee().getName() : "",
                c.getCreatedAt() != null ? c.getCreatedAt().format(FMT) : "",
                c.getResolvedAt() != null ? c.getResolvedAt().format(FMT) : "",
                c.getSupportCount()
            );
        }
        w.flush();
    }

    private void exportHTML(HttpServletResponse resp, List<Complaint> list, Complaint.Status status) throws IOException {
        resp.setContentType("text/html;charset=UTF-8");
        resp.setHeader("Content-Disposition", "inline; filename=civicsense_report.html");

        PrintWriter w = resp.getWriter();
        w.println("<!DOCTYPE html><html><head><meta charset='UTF-8'>");
        w.println("<title>CivicSense Report</title>");
        w.println("<style>body{font-family:Arial,sans-serif;margin:20px;color:#333;}");
        w.println("h1{color:#1E4D7B;}table{width:100%;border-collapse:collapse;margin-top:20px;}");
        w.println("th{background:#1E4D7B;color:white;padding:10px;text-align:left;font-size:12px;}");
        w.println("td{padding:8px 10px;border-bottom:1px solid #E5E7EB;font-size:11px;}");
        w.println("tr:nth-child(even){background:#F9FAFB;}");
        w.println(".badge{padding:2px 8px;border-radius:999px;font-size:10px;font-weight:700;}");
        w.println("@media print{body{margin:0;}}</style></head><body>");
        w.println("<div style='display:flex;justify-content:space-between;align-items:center;margin-bottom:20px;'>");
        w.println("<div><h1>CivicSense — Complaint Report</h1>");
        w.println("<p style='color:#6B7280;font-size:13px;'>Generated: " + LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd MMM yyyy, hh:mm a")) + "</p></div>");
        w.println("<div style='text-align:right;'><div style='font-size:24px;font-weight:900;color:#1E4D7B;'>" + list.size() + "</div><div style='font-size:12px;color:#9CA3AF;'>Total Records</div></div></div>");

        w.println("<table><thead><tr><th>Complaint ID</th><th>Title</th><th>Category</th><th>Priority</th><th>Status</th><th>Ward</th><th>Department</th><th>Filed On</th></tr></thead><tbody>");
        for (Complaint c : list) {
            w.printf("<tr><td><b>%s</b></td><td>%s</td><td>%s</td><td>%s</td><td><span class='badge'>%s</span></td><td>%s</td><td>%s</td><td>%s</td></tr>%n",
                safe(c.getComplaintId()), safe(c.getTitle()), c.getCategory(), c.getPriority(),
                c.getStatus(), safe(c.getWard()),
                c.getDepartment() != null ? c.getDepartment().getName() : "—",
                c.getCreatedAt() != null ? c.getCreatedAt().format(DateTimeFormatter.ofPattern("dd MMM yyyy")) : "—"
            );
        }
        w.println("</tbody></table>");
        w.println("<p style='margin-top:20px;font-size:11px;color:#9CA3AF;text-align:center;'>© 2025 CivicSense — Hubballi-Dharwad Municipal Corporation</p>");
        w.println("<script>window.print();</script></body></html>");
        w.flush();
    }

    private String safe(String s) {
        if (s == null) return "";
        return s.replace("\"", "\"\"").replace("\n", " ").replace("\r", "");
    }
}
