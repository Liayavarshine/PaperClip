package com.paperclip.dao;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Database connection manager for Supabase (PostgreSQL) using JDBC.
 * Reads connection settings from environment variables or classpath resources (db.properties) with robust fallbacks.
 */
public class DBConnection {

    private static String jdbcUrl = "jdbc:postgresql://localhost:5432/ai_orchestrator_db";
    private static String dbUsername = "postgres";
    private static String dbPassword = "root";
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
                if (props.getProperty("db.driver") != null && !props.getProperty("db.driver").trim().isEmpty()) {
                    dbDriver = props.getProperty("db.driver").trim();
                }
            }

            // Priority 2: Override with Supabase Cloud environment variables if present
            String envSupabaseUrl = System.getenv("SUPABASE_DB_URL");
            if (envSupabaseUrl == null || envSupabaseUrl.isEmpty()) {
                envSupabaseUrl = System.getenv("DATABASE_URL");
            }
            if (envSupabaseUrl != null && !envSupabaseUrl.trim().isEmpty()) {
                jdbcUrl = envSupabaseUrl.trim();
                dbDriver = "org.postgresql.Driver";
            }

            String envSupabaseUser = System.getenv("SUPABASE_DB_USER");
            if (envSupabaseUser != null && !envSupabaseUser.trim().isEmpty()) {
                dbUsername = envSupabaseUser.trim();
            }

            String envSupabasePass = System.getenv("SUPABASE_DB_PASSWORD");
            if (envSupabasePass != null && !envSupabasePass.trim().isEmpty()) {
                dbPassword = envSupabasePass.trim();
            }

            // Ensure PostgreSQL driver
            if (jdbcUrl.startsWith("jdbc:postgresql:")) {
                dbDriver = "org.postgresql.Driver";
            }

            Class.forName(dbDriver);
        } catch (Exception e) {
            System.err.println("DBConnection Initialization Warning: " + e.getMessage());
        }
    }

    /**
     * Obtains a new connection to the Supabase / PostgreSQL database.
     */
    public static Connection getConnection() throws SQLException {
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
