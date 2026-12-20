<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Resumen del pedido"/>
<%@ include file="plantilla/cabecera.jspf" %>
<c:set var="p" value="${r.pedido}"/>
<h1>Pedido N.º ${p.codigo}</h1>
<c:if test="${not p.activo()}"><div class="anulado">Este pedido está ANULADO y no se suma en las ventas.</div></c:if>

<div class="rejilla" style="grid-template-columns: minmax(0,2fr) minmax(260px,1fr); align-items:start">
    <div class="tarjeta">
        <div class="cliente" style="margin-bottom:1rem">
            <img src="${ctx}/foto/${r.cliente.foto}" alt="Foto del cliente">
            <div>
                <strong><c:out value="${r.cliente.nombreCompleto()}"/></strong><br>
                <span class="ayuda">${r.cliente.documento()} · <c:out value="${r.cliente.email}"/></span><br>
                <span class="ayuda">${p.fechaTexto()} · Atendido por <c:out value="${p.usuario}"/></span>
            </div>
        </div>

        <div class="item-resumen">
            <img src="${ctx}/carta/sabores/${r.sabor.imagen}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
            <div><span class="ayuda">Sabor de helado</span><br><strong><c:out value="${r.sabor.descripcion}"/></strong></div>
            <span class="precio">$ <fmt:formatNumber value="${r.precioSabor}" minFractionDigits="2"/></span>
        </div>
        <div class="item-resumen">
            <img src="${ctx}/carta/conos/${r.tipoCono.imagen}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
            <div><span class="ayuda">Tipo de cono</span><br><strong><c:out value="${r.tipoCono.descripcion}"/></strong></div>
            <span class="precio">$ <fmt:formatNumber value="${r.precioCono}" minFractionDigits="2"/></span>
        </div>
        <c:choose>
            <c:when test="${empty r.complementos}">
                <div class="item-resumen"><div><span class="ayuda">Complementos</span><br><strong>Ninguno</strong></div></div>
            </c:when>
            <c:otherwise>
                <c:forEach items="${r.complementos}" var="d">
                    <div class="item-resumen">
                        <img src="${ctx}/carta/complementos/${d.complemento.imagen}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
                        <div><span class="ayuda">Complemento</span><br><strong><c:out value="${d.complemento.descripcion}"/></strong></div>
                        <span class="precio">$ <fmt:formatNumber value="${d.precio}" minFractionDigits="2"/></span>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>

    <aside class="tarjeta">
        <h2>Valores</h2>
        <table class="totales">
            <tr><td>Subtotal</td><td>$ <fmt:formatNumber value="${p.subtotal}" minFractionDigits="2"/></td></tr>
            <tr><td>IVA</td><td>$ <fmt:formatNumber value="${p.iva}" minFractionDigits="2"/></td></tr>
            <tr class="total"><td>Total</td><td>$ <fmt:formatNumber value="${p.total}" minFractionDigits="2"/></td></tr>
        </table>
        <div class="no-imprimir" style="display:grid; gap:.5rem; margin-top:1rem">
            <c:if test="${s.puede('2P1')}"><a class="btn" href="${ctx}/pedidos?nuevo">Nuevo pedido</a></c:if>
            <c:if test="${s.puede('2P1')}"><a class="btn sec" href="${ctx}/pedidos?nuevo&amp;cliente=${r.cliente.codigo}">Otro pedido para este cliente</a></c:if>
            <c:if test="${s.puede('2P2')}"><a class="btn sec" href="${ctx}/pedidos">Ver pedidos</a></c:if>
            <button class="btn sec" type="button" onclick="window.print()">Imprimir</button>
        </div>
    </aside>
</div>
<%@ include file="plantilla/pie.jspf" %>
