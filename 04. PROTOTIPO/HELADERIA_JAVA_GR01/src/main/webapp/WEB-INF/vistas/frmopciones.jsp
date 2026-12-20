<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Opciones"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Opciones del sistema</h1>
<p class="ayuda">Consulta de las opciones de menú y de los perfiles que las tienen vigentes. Para cambiarlo use «Asignar opción a perfil».</p>
<c:forEach items="${grupos}" var="g">
    <div class="tarjeta">
        <h2><c:out value="${g.key}"/></h2>
        <div class="tabla-scroll">
            <table class="datos">
                <thead><tr><th>Código</th><th>Opción</th><th>Perfiles</th><th>Pantalla</th></tr></thead>
                <tbody>
                <c:forEach items="${g.value}" var="cat">
                    <tr class="cat-fila"><td colspan="4"><c:out value="${cat.key}"/></td></tr>
                    <c:forEach items="${cat.value}" var="o">
                        <tr>
                            <td><strong>${o.codigo}</strong></td>
                            <td><c:out value="${o.descripcion}"/></td>
                            <td><c:out value="${o.perfiles}"/></td>
                            <td><span class="etiqueta ${o.disponible ? 'A' : 'I'}">${o.disponible ? 'Disponible' : 'En construcción'}</span></td>
                        </tr>
                    </c:forEach>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</c:forEach>
<%@ include file="plantilla/pie.jspf" %>
