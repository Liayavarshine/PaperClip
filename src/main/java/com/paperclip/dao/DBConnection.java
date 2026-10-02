package com.paperclip.dao;

import java.io.InputStream;
import java.net.URI;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Database connection manager for Supabase Cloud using JDBC.
 * Reads connection settings from environment variables (SUPABASE_DB_URL, DATABASE_URL)
 * or classpath resources (db.properties). Supports both standard Supabase URIs and JDBC URLs.
 */
public class DBConnection {

    private static String jdbcUrl = "";
    private static String dbUsername = "";
    private static String dbPassword = "";
    private static String dbDriver = "org.postgresql.Driver";

    static {
        try {
            // Priority 1: Load from classpath properties (db.properties)
            InputStream is = DBConnection.class.getClassLoader().getResourceAsStream("db.properties");
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                if (props.getProperty("db.url") != null && !props.getProperty("db.url").trim().isEmpty()) {
                    jdbcUrl = props.getProperty("db.url").trim();
                }
                if (props.getProperty("db.username") != null && !props.getProperty("db.username").trim().isEmpty()) {
                    dbUsername = props.getProperty("db.username").trim();
                }
                if (props.getProperty("db.password") != null) {
                    dbPassword = props.getProperty("db.password").trim();
                }
            }

            // Priority 2: Override with Supabase Cloud environment variables if present
            String envSupabaseUrl = System.getenv("SUPABASE_DB_URL");
            if (envSupabaseUrl == null || envSupabaseUrl.isEmpty()) {
                envSupabaseUrl = System.getenv("DATABASE_URL");
            }
            if (envSupabaseUrl != null && !envSupabaseUrl.trim().isEmpty()) {
                jdbcUrl = envSupabaseUrl.trim();
            }

            String envSupabaseUser = System.getenv("SUPABASE_DB_USER");
            if (envSupabaseUser != null && !envSupabaseUser.trim().isEmpty()) {
                dbUsername = envSupabaseUser.trim();
            }

            String envSupabasePass = System.getenv("SUPABASE_DB_PASSWORD");
            if (envSupabasePass != null && !envSupabasePass.trim().isEmpty()) {
                dbPassword = envSupabasePass.trim();
            }

            // Convert standard Supabase URI (postgresql://user:pass@host:port/dbname) to JDBC URL
            if (jdbcUrl.startsWith("postgresql://") || jdbcUrl.startsWith("postgres://")) {
                try {
                    URI uri = new URI(jdbcUrl);
                    String userInfo = uri.getUserInfo();
                    if (userInfo != null && userInfo.contains(":")) {
                        String[] parts = userInfo.split(":", 2);
                        if (dbUsername.isEmpty()) dbUsername = parts[0];
                        if (dbPassword.isEmpty()) dbPassword = parts[1];
                    }
                    String host = uri.getHost();
                    int port = uri.getPort() != -1 ? uri.getPort() : 5432;
                    String path = uri.getPath();
                    if (path == null || path.isEmpty() || path.equals("/")) path = "/postgres";
                    
                    jdbcUrl = "jdbc:postgresql://" + host + ":" + port + path + "?sslmode=require";
                } catch (Exception uriEx) {
                    jdbcUrl = "jdbc:" + jdbcUrl;
                }
            }

            Class.forName(dbDriver);
        } catch (Exception e) {
            System.err.println("Supabase DBConnection Initialization Warning: " + e.getMessage());
        }
    }

    /**
     * Obtains a new connection to the Supabase Cloud database.
     */
    public static Connection getConnection() throws SQLException {
        if (jdbcUrl == null || jdbcUrl.trim().isEmpty()) {
            throw new SQLException("Supabase connection URL is not configured. Please set SUPABASE_DB_URL or update src/main/resources/db.properties.");
        }
        return DriverManager.getConnection(jdbcUrl, dbUsername, dbPassword);
    }

    /**
     * Safely closes AutoCloseable JDBC resources.
     */
    public static void close(AutoCloseable... resources) {
        for (AutoCloseable res : resources) {
            if (res != null) {
                try {
                    res.close();
                } catch (Exception ignored) {
                }
            }
        }
    }
}
