<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Inicio"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Hola, <c:out value="${s.nombre}"/> 👋</h1>
<p class="ayuda">
    <c:choose>
        <c:when test="${s.administrador()}">Perfil vigente: Administrador del sistema.</c:when>
        <c:otherwise>Estas son las opciones habilitadas para su perfil.</c:otherwise>
    </c:choose>
</p>
<c:if test="${empty s.menu}">
    <div class="tarjeta">
        <h2>Su usuario aún no tiene opciones habilitadas</h2>
        <p>No tiene ningún perfil vigente. Solicite al administrador del sistema que le asigne uno.
            Mientras tanto puede cambiar su clave o cerrar la sesión.</p>
    </div>
</c:if>
<c:forEach items="${s.menu}" var="grupo">
    <h2><c:out value="${grupo.key}"/></h2>
    <c:set var="seccion" value=""/>
    <c:forEach items="${grupo.value}" var="op">
        <c:if test="${op.categoria != seccion}">
            <c:if test="${not empty seccion}"></div></c:if>
            <h3 class="seccion"><c:out value="${op.categoria}"/></h3>
            <div class="accesos" style="margin-bottom:1rem">
            <c:set var="seccion" value="${op.categoria}"/>
        </c:if>
        <a class="acceso ${op.enConstruccion ? 'off' : ''}" href="${ctx}/${op.url}">
            <b><c:out value="${op.descripcion}"/></b>
            <span class="ayuda">${op.enConstruccion ? 'En construcción' : 'Opción '.concat(op.codigo)}</span>
        </a>
    </c:forEach>
    <c:if test="${not empty seccion}"></div></c:if>
</c:forEach>
<%@ include file="plantilla/pie.jspf" %>
