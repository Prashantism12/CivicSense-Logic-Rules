package com.civicsense.controller;

import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.util.Locale;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.civicsense.util.UploadStore;

/** Serves complaint photos and employee evidence photos from the shared upload folder. */
@WebServlet("/uploads/*")
public class UploadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String info = req.getPathInfo();           // e.g. /complaints/abc.jpg
        File f = UploadStore.resolve(info == null ? null : info.substring(1));
        if (f == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        String name = f.getName().toLowerCase(Locale.ROOT);
        String type = name.endsWith(".png") ? "image/png"
                    : name.endsWith(".webp") ? "image/webp"
                    : name.endsWith(".gif") ? "image/gif" : "image/jpeg";
        resp.setContentType(type);
        resp.setContentLengthLong(f.length());
        resp.setHeader("Cache-Control", "public, max-age=86400");
        resp.setHeader("X-Content-Type-Options", "nosniff");
        try (OutputStream out = resp.getOutputStream()) {
            Files.copy(f.toPath(), out);
        }
    }
}
