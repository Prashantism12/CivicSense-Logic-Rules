package com.civicsense.util;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/**
 * Single place that decides where uploaded photos live on disk.
 *
 * Photos are stored OUTSIDE the Tomcat webapp folder (default:
 * ~/civicsense-uploads) so they survive "mvn clean" / redeploys, and every
 * portal (citizen, admin, employee) reads the same files through /uploads/*.
 *
 * Override the folder with env var CIVICSENSE_UPLOAD_DIR or
 * -Dcivicsense.upload.dir=...
 */
public final class UploadStore {

    private static final Set<String> ALLOWED = Set.of("jpg", "jpeg", "png", "webp", "gif");
    private static final File ROOT;

    static {
        String dir = System.getenv("CIVICSENSE_UPLOAD_DIR");
        if (dir == null || dir.trim().isEmpty()) dir = System.getProperty("civicsense.upload.dir");
        if (dir == null || dir.trim().isEmpty()) dir = System.getProperty("user.home") + File.separator + "civicsense-uploads";
        ROOT = new File(dir.trim());
        ROOT.mkdirs();
    }

    private UploadStore() {}

    public static File root() { return ROOT; }

    /** Saves bytes under /uploads/{folder}/ and returns the public URL path (e.g. /uploads/complaints/abc.jpg). */
    public static String save(String folder, String originalName, byte[] data) throws IOException {
        String ext = extensionOf(originalName);
        if (!ALLOWED.contains(ext)) {
            throw new IllegalArgumentException("Only JPG, PNG, WEBP or GIF images are allowed.");
        }
        if (!looksLikeImage(data, ext)) {
            throw new IllegalArgumentException("That file is not a valid image.");
        }
        File dir = new File(ROOT, folder);
        dir.mkdirs();
        String name = UUID.randomUUID().toString().replace("-", "") + "." + ext;
        Files.write(new File(dir, name).toPath(), data);
        return "/uploads/" + folder + "/" + name;
    }

    /** Checks the first bytes of the file so a renamed script/HTML file cannot be uploaded as an image. */
    static boolean looksLikeImage(byte[] d, String ext) {
        if (d == null || d.length < 12) return false;
        switch (ext) {
            case "jpg": case "jpeg":
                return (d[0] & 0xFF) == 0xFF && (d[1] & 0xFF) == 0xD8;
            case "png":
                return (d[0] & 0xFF) == 0x89 && d[1] == 'P' && d[2] == 'N' && d[3] == 'G';
            case "gif":
                return d[0] == 'G' && d[1] == 'I' && d[2] == 'F' && d[3] == '8';
            case "webp":
                return d[0] == 'R' && d[1] == 'I' && d[2] == 'F' && d[3] == 'F' && d[8] == 'W' && d[9] == 'E' && d[10] == 'B' && d[11] == 'P';
            default:
                return false;
        }
    }

    /** Resolves a /uploads/... sub-path to a file, or null if it escapes the upload folder. */
    public static File resolve(String subPath) {
        if (subPath == null || subPath.isEmpty()) return null;
        try {
            Path base = ROOT.toPath().toRealPath();
            Path p = Paths.get(ROOT.getPath(), subPath).normalize();
            if (!p.startsWith(ROOT.toPath().normalize())) return null;
            if (!Files.isRegularFile(p)) return null;
            if (!p.toRealPath().startsWith(base)) return null;
            return p.toFile();
        } catch (Exception e) {
            return null;
        }
    }

    public static String extensionOf(String name) {
        if (name == null) return "jpg";
        int dot = name.lastIndexOf('.');
        if (dot < 0 || dot == name.length() - 1) return "jpg";
        return name.substring(dot + 1).toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]", "");
    }
}
