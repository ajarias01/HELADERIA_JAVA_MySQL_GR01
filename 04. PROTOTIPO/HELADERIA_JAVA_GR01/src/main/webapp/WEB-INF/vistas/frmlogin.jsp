<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Ingresar · Heladería Master Monster</title>
    <link rel="stylesheet" href="${ctx}/css/estilos.css">
</head>
<body class="login">
<form class="tarjeta" method="post" action="${ctx}/login" autocomplete="off">
    <div class="logo">🍦</div>
    <h1>Heladería Master Monster</h1>
    <p class="ayuda" style="text-align:center">Sistema de Gestión · Ingreso al sistema</p>

    <c:if test="${not empty sessionScope.aviso}">
        <div class="aviso"><c:out value="${sessionScope.aviso}"/></div>
        <c:remove var="aviso" scope="session"/>
    </c:if>
    <c:if test="${not empty error}">
        <div class="errores" role="alert"><c:out value="${error}"/></div>
    </c:if>

    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
    <label for="login">Usuario</label>
    <input type="text" id="login" name="login" maxlength="64" required autofocus value="<c:out value='${login}'/>">
    <label for="clave">Contraseña</label>
    <input type="password" id="clave" name="clave" maxlength="64" required>
    <button class="btn" type="submit">Ingresar</button>
</form>
</body>
</html>
