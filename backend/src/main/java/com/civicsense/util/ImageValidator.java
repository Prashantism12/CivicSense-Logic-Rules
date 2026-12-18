package com.civicsense.util;

import java.awt.image.BufferedImage;
import java.io.InputStream;

import javax.imageio.ImageIO;

public class ImageValidator {

    // Kept for compatibility with existing code.
    // It is no longer used to reject submissions.
    public static final double THRESHOLD = 0.0;

    /**
     * Reads the uploaded image.
     * Returns null if the file is not a readable image.
     */
    public BufferedImage readImage(InputStream stream) {
        try {
            if (stream == null) {
                return null;
            }

            return ImageIO.read(stream);

        } catch (Exception e) {
            return null;
        }
    }

    /**
     * Returns an informational image-quality score.
     * The score does NOT block complaint submission.
     */
    public double validate(BufferedImage img) {

        if (img == null) {
            return 0.0;
        }

        int width = img.getWidth();
        int height = img.getHeight();

        if (width <= 0 || height <= 0) {
            return 0.0;
        }

        // Valid image = accepted.
        return 1.0;
    }
}