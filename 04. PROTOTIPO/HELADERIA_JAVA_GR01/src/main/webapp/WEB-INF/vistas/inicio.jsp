<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="sghm" tagdir="/WEB-INF/tags" %>
<sghm:marco titulo="Sesión iniciada" menu="true">
    <c:if test="${not empty sessionScope.aviso}">
        <p class="estado" role="status"><c:out value="${sessionScope.aviso}" /></p>
        <c:remove var="aviso" scope="session" />
    </c:if>
    <p class="estado">✓ Sesión iniciada</p>
    <h1 id="titulo">Hola, <c:out value="${sessionScope.sesion.nombre}" />.</h1>
    <p class="introduccion">Ingresaste al prototipo del Sistema de Gestión de la Heladería Master Monster. Usa el menú superior para navegar por los subsistemas.</p>
</sghm:marco>
