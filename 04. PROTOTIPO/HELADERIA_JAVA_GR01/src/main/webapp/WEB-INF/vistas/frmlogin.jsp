<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="sghm" tagdir="/WEB-INF/tags" %>
<sghm:marco titulo="Iniciar sesión">
    <h1 id="titulo">Iniciar sesión</h1>
    <p class="introduccion">Ingresa tus credenciales para acceder al Sistema de Gestión de la Heladería Master Monster.</p>
    <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <c:if test="${not empty sessionScope.aviso}">
            <p class="estado" role="status"><c:out value="${sessionScope.aviso}" /></p>
            <c:remove var="aviso" scope="session" />
        </c:if>
        <c:if test="${not empty requestScope.error}">
            <p class="alerta" role="alert"><c:out value="${requestScope.error}" /></p>
        </c:if>
        <div class="campo">
            <label for="login">Usuario</label>
            <input id="login" name="login" value="<c:out value='${requestScope.login}' />" placeholder="Escribe tu usuario" autocomplete="username" maxlength="64" required>
        </div>
        <div class="campo">
            <label for="clave">Contraseña</label>
            <div class="entrada-clave">
                <input id="clave" name="clave" type="password" placeholder="Escribe tu contraseña" autocomplete="current-password" maxlength="64" required>
                <button type="button" class="ver-clave" aria-controls="clave" hidden>Mostrar</button>
            </div>
        </div>
        <button class="accion accion-ingresar" type="submit">Ingresar <span aria-hidden="true">→</span></button>
    </form>
    <footer class="pie">
        <span>SGHM · GRUPO 01</span>
        <span>HELADERÍA MASTER MONSTER</span>
    </footer>
</sghm:marco>
