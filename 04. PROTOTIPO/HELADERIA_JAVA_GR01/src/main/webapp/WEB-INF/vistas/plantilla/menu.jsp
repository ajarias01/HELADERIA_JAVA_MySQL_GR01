<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="base" value="${pageContext.request.contextPath}" />
<c:set var="sm" value="${sessionScope.sesion}" />
<c:if test="${not empty sm}">
<link rel="stylesheet" href="${base}/css/menu.css">
<nav class="menu-sghm" aria-label="Menú principal">
    <a class="menu-marca" href="${base}/inicio"><span class="menu-escudo" aria-hidden="true">M</span> SGHM</a>
    <ul class="menu-barra">
        <li class="menu-item">
            <button class="menu-boton" type="button" aria-haspopup="true" aria-expanded="false">Archivo</button>
            <div class="menu-desplegable">
                <span class="menu-pronto" aria-disabled="true">Conectar</span>
                <form action="${base}/logout" method="post">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <button class="menu-enlace" type="submit">Desconectar</button>
                </form>
                <hr>
                <button class="menu-enlace" type="button" id="menu-imprimir">Imprimir datos</button>
                <a href="${base}/construccion?op=exportar">Exportar datos</a>
                <hr>
                <form action="${base}/logout" method="post">
                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                    <button class="menu-enlace" type="submit">Salir</button>
                </form>
            </div>
        </li>
        <%-- Con clave temporal solo se puede cambiar la clave o salir (RN-022). --%>
        <c:if test="${empty sessionScope.claveTemporal}">
        <c:forEach var="sis" items="${sm.menu}">
            <c:set var="accesible" value="${not empty sis.value}" />
            <li class="menu-item ${accesible ? '' : 'menu-sin-acceso'}">
                <button class="menu-boton" type="button" aria-haspopup="true" aria-expanded="false"
                        title="${accesible ? '' : 'Sin opciones asignadas'}"><c:out value="${sis.key}" /><c:if test="${not accesible}"> <span aria-hidden="true">🔒</span></c:if></button>
                <div class="menu-desplegable">
                    <c:if test="${not accesible}"><span class="menu-pronto" aria-disabled="true">No tienes opciones asignadas en este subsistema.</span></c:if>
                    <c:set var="grupo" value="" />
                    <c:forEach var="op" items="${sis.value}">
                        <c:if test="${op.categoria ne grupo}">
                            <p class="menu-grupo"><c:out value="${op.categoria}" /></p>
                            <c:set var="grupo" value="${op.categoria}" />
                        </c:if>
                        <c:choose>
                            <c:when test="${op.disponible()}"><a href="${base}/${op.url}"><c:out value="${op.descripcion}" /></a></c:when>
                            <c:otherwise><span class="menu-pronto" aria-disabled="true"><c:out value="${op.descripcion}" /></span></c:otherwise>
                        </c:choose>
                    </c:forEach>
                </div>
            </li>
        </c:forEach>
        </c:if>
        <li class="menu-item">
            <button class="menu-boton" type="button" aria-haspopup="true" aria-expanded="false">Ayuda</button>
            <div class="menu-desplegable menu-derecha">
                <button class="menu-enlace" type="button" id="menu-acerca">Acerca de</button>
                <a href="${base}/construccion?op=ayuda">Ayuda en línea (diccionario del sistema)</a>
            </div>
        </li>
    </ul>
    <dialog id="dialogo-acerca" class="menu-dialogo">
        <h2>SGHM</h2>
        <p>Sistema de Gestión de la Heladería Master Monster.</p>
        <p>Subsistemas: <c:forEach var="sis" items="${sm.menu}" varStatus="v"><c:out value="${sis.key}" />${v.last ? '.' : (v.index == sm.menu.size() - 2 ? ' y ' : ', ')}</c:forEach></p>
        <form method="dialog"><button class="accion" type="submit">Cerrar</button></form>
    </dialog>
</nav>
<script src="${base}/js/menu.js?v=3" defer></script>
</c:if>
