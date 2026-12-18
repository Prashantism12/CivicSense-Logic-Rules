package com.civicsense.controller;

import com.civicsense.dao.EmployeeDAO;
import com.civicsense.model.Employee;
import com.google.gson.Gson;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/api/employees")
public class EmployeeAPIServlet extends HttpServlet {

    private EmployeeDAO empDAO;
    private final Gson gson = new Gson();

    @Override
    public void init() {
        empDAO = (EmployeeDAO) getServletContext().getAttribute("empDAO");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-cache");
        HttpSession hs = req.getSession(false);
        com.civicsense.model.User au = hs == null ? null : (com.civicsense.model.User) hs.getAttribute("user");
        if (au == null || (au.getRole() != com.civicsense.model.User.Role.ADMIN && au.getRole() != com.civicsense.model.User.Role.SUPER_ADMIN)) {
            resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
            resp.getWriter().write("[]");
            return;
        }

        String deptIdStr = req.getParameter("deptId");
        List<Employee> emps;

        try {
            if (deptIdStr != null && !deptIdStr.isEmpty()) {
                emps = empDAO.findByDept(Long.parseLong(deptIdStr));
            } else {
                emps = empDAO.findAll();
            }
        } catch (Exception e) {
            resp.getWriter().write("[]");
            return;
        }

        List<Map<String, Object>> result = new ArrayList<>();
        for (Employee e : emps) {
            if (e.getEmployeeStatus() != Employee.EmployeeStatus.ACTIVE) continue;
            Map<String, Object> emp = new HashMap<>();
            emp.put("id",            e.getId());
            emp.put("name",          e.getName() != null ? e.getName() : "");
            emp.put("designation",   e.getDesignation() != null ? e.getDesignation() : "Field Officer");
            emp.put("activeTasks",   e.getActiveTaskCount());
            emp.put("totalResolved", e.getTotalResolved() != null ? e.getTotalResolved() : 0);
            emp.put("rating",        e.getPerformanceRating() != null ? e.getPerformanceRating() : 0.0);
            result.add(emp);
        }

        resp.getWriter().write(gson.toJson(result));
    }
}
