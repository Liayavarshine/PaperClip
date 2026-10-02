package com.paperclip.util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Utility for hashing and verifying passwords using SHA-256.
 */
public class PasswordUtil {

    /**
     * Compute SHA-256 hash of a plain text string.
     */
    public static String hashPassword(String plainPassword) {
        if (plainPassword == null) {
            return null;
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] encodedHash = digest.digest(plainPassword.getBytes(StandardCharsets.UTF_8));
            StringBuilder hexString = new StringBuilder();
            for (byte b : encodedHash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) {
                    hexString.append('0');
                }
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 algorithm not available", e);
        }
    }

    /**
     * Verify a plain text password against either a stored SHA-256 hash or plain text.
     */
    public static boolean checkPassword(String plainPassword, String storedHashOrPassword) {
        if (plainPassword == null || storedHashOrPassword == null) {
            return false;
        }
        // Check hash equality
        String hashed = hashPassword(plainPassword);
        if (hashed.equalsIgnoreCase(storedHashOrPassword)) {
            return true;
        }
        // Direct plaintext check fallback for student demo flexibility
        return plainPassword.equals(storedHashOrPassword);
    }
}
