<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="${opcion.descripcion}"/>
<%@ include file="plantilla/cabecera.jspf" %>
<div class="construccion">
    <div class="icono" aria-hidden="true">🚧</div>
    <p class="ruta"><c:out value="${subsistema}"/> › <c:out value="${opcion.categoria}"/></p>
    <h1><c:out value="${opcion.descripcion}"/></h1>
    <p class="mensaje">Esta pantalla está <strong>en construcción</strong>.</p>
    <p class="ayuda">${empty opcion.codigo ? 'La opción ya forma parte del menú' : 'La opción ya forma parte del menú y de los perfiles (código '.concat(opcion.codigo).concat(')')}, pero su funcionalidad
        se incorporará en una próxima versión del sistema.</p>
    <p><a class="btn" href="${ctx}/inicio">Volver al inicio</a></p>
</div>
<%@ include file="plantilla/pie.jspf" %>
