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
<c:forEach items="${s.menu}" var="grupo">
    <h2><c:out value="${grupo.key}"/></h2>
    <div class="accesos" style="margin-bottom:1.5rem">
        <c:forEach items="${grupo.value}" var="op">
            <c:choose>
                <c:when test="${op.disponible()}">
                    <a class="acceso" href="${ctx}/${op.url}"><b><c:out value="${op.descripcion}"/></b><span class="ayuda">Opción ${op.codigo}</span></a>
                </c:when>
                <c:otherwise>
                    <div class="acceso off"><b><c:out value="${op.descripcion}"/></b><span class="ayuda">Próxima iteración</span></div>
                </c:otherwise>
            </c:choose>
        </c:forEach>
    </div>
</c:forEach>
<%@ include file="plantilla/pie.jspf" %>
