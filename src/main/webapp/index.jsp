<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Redirect root to dashboard (AuthFilter handles session checks)
    response.sendRedirect(request.getContextPath() + "/dashboard");
%>
