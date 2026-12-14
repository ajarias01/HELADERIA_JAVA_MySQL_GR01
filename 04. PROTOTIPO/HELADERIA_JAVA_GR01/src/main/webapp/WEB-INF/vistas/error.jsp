<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="codigo" value="${requestScope['jakarta.servlet.error.status_code']}"/>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Aviso · Heladería Master Monster</title>
    <link rel="stylesheet" href="${ctx}/css/estilos.css">
</head>
<body class="login">
<div class="tarjeta" style="text-align:center">
    <div class="logo">🍨</div>
    <h1>
        <c:choose>
            <c:when test="${codigo == 403}">Acceso no permitido</c:when>
            <c:when test="${codigo == 404}">No encontrado</c:when>
            <c:otherwise>Algo salió mal</c:otherwise>
        </c:choose>
    </h1>
    <p>
        <c:choose>
            <c:when test="${codigo == 500}">No se pudo completar la operación. Verifique que XAMPP (MySQL) esté encendido e intente de nuevo.</c:when>
            <c:otherwise><c:out value="${requestScope['jakarta.servlet.error.message']}" default="La página solicitada no está disponible."/></c:otherwise>
        </c:choose>
    </p>
    <a class="btn" href="${ctx}/inicio">Volver al inicio</a>
</div>
</body>
</html>
