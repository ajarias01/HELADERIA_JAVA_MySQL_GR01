<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Consultar pedidos"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Consultar pedidos</h1>

<form class="tarjeta" method="get" action="${ctx}/pedidos">
    <div class="fila">
        <div><label for="desde">Desde</label><input type="date" id="desde" name="desde" value="${desde}"></div>
        <div><label for="hasta">Hasta</label><input type="date" id="hasta" name="hasta" value="${hasta}"></div>
        <div><label for="cliente">Cliente <span class="ayuda">(nombre o documento)</span></label>
            <input type="text" id="cliente" name="cliente" maxlength="60" value="<c:out value='${cliente}'/>"></div>
        <div><label for="estado">Estado</label>
            <select id="estado" name="estado">
                <option value="">Todos</option>
                <option value="A" ${estado == 'A' ? 'selected' : ''}>Activos</option>
                <option value="I" ${estado == 'I' ? 'selected' : ''}>Anulados</option>
            </select></div>
        <button class="btn" type="submit">Buscar</button>
    </div>
    <c:if test="${not s.administrador()}"><p class="ayuda">Se muestran solo los pedidos que usted registró.</p></c:if>
</form>

<div class="tarjeta">
    <h2>${lista.size()} pedido(s) · Total activos: $ <fmt:formatNumber value="${totalActivos}" minFractionDigits="2"/></h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay pedidos con esos filtros.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>N.º</th><th>Fecha</th><th>Cliente</th><th>Helado</th><th>Usuario</th>
                        <th>Total</th><th>Estado</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="p">
                        <tr>
                            <td>${p.codigo}</td>
                            <td>${p.fechaTexto()}</td>
                            <td><c:out value="${p.cliente}"/><br><span class="ayuda">${p.documento}</span></td>
                            <td><c:out value="${p.sabor}"/> · cono <c:out value="${p.tipoCono}"/></td>
                            <td><c:out value="${p.usuario}"/></td>
                            <td class="num">$ <fmt:formatNumber value="${p.total}" minFractionDigits="2"/></td>
                            <td><span class="etiqueta ${p.estado}">${p.activo() ? 'Activo' : 'Anulado'}</span></td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/pedidos?ver=${p.codigo}">Ver</a>
                                <c:if test="${s.administrador() and p.activo()}">
                                    <form method="post" action="${ctx}/pedidos" data-confirmar="¿Anular el pedido N.º ${p.codigo}? Esta acción no se puede deshacer.">
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="accion" value="anular">
                                        <input type="hidden" name="codigo" value="${p.codigo}">
                                        <input type="hidden" name="filtros" value="<c:out value='${filtros}'/>">
                                        <button class="btn chico peligro" type="submit">Anular</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>
<%@ include file="plantilla/pie.jspf" %>
