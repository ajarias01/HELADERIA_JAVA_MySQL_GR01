<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Registrar pedido"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Registrar pedido</h1>

<%-- Paso 1: elegir al cliente de la lista --%>
<div class="tarjeta">
    <h2>1. Cliente</h2>
    <form method="get" action="${ctx}/pedidos">
        <input type="hidden" name="nuevo" value="">
        <div class="fila">
            <div style="flex:1 1 220px"><label for="buscaCliente">Filtrar la lista</label>
                <input type="search" id="buscaCliente" placeholder="Nombre, apellido o documento…" data-filtra-select="cliente" autocomplete="off"></div>
            <div style="flex:2 1 360px"><label for="cliente">Cliente</label>
                <select id="cliente" name="cliente" onchange="this.form.submit()">
                    <option value="">— Seleccione un cliente —</option>
                    <c:forEach items="${clientes}" var="c">
                        <option value="${c.codigo}" ${c.codigo == codigoCliente ? 'selected' : ''}><c:out value="${c.apellidos}"/> <c:out value="${c.nombres}"/> · ${c.documento()}</option>
                    </c:forEach>
                </select></div>
            <button class="btn sec" type="submit">Seleccionar</button>
            <a class="btn menta" href="${ctx}/clientes?nuevo&amp;volver=pedido">+ Cliente nuevo</a>
        </div>
    </form>
    <c:if test="${not empty cliente}">
        <div class="cliente" style="margin-top:1rem">
            <img src="${ctx}/foto/${cliente.foto}" alt="Foto de ${cliente.nombres}" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
            <div>
                <strong><c:out value="${cliente.nombreCompleto()}"/></strong> <span class="ayuda">${cliente.codigo}</span><br>
                <span class="ayuda">${cliente.documento()} · <c:out value="${cliente.email}"/></span><br>
                <c:if test="${s.puede('2B1')}"><a href="${ctx}/clientes?editar=${cliente.codigo}">Editar datos</a></c:if>
            </div>
        </div>
    </c:if>
    <c:if test="${not empty clienteInactivo}">
        <div class="cliente" style="margin-top:1rem">
            <img src="${ctx}/foto/${clienteInactivo.foto}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
            <div>
                <strong><c:out value="${clienteInactivo.nombreCompleto()}"/></strong> <span class="etiqueta I">Inactivo</span><br>
                <span class="ayuda">Un cliente inactivo no puede registrar pedidos nuevos.</span><br>
                <c:if test="${s.puede('2B1')}"><a href="${ctx}/clientes?editar=${clienteInactivo.codigo}">Abrir ficha para reactivarlo</a></c:if>
            </div>
        </div>
    </c:if>
    <c:if test="${clienteNoExiste}"><p style="margin-top:1rem">El cliente seleccionado no existe.</p></c:if>
</div>

<c:if test="${not empty cliente}">
<form id="frmPedido" method="post" action="${ctx}/pedidos" data-iva="${tarifaIva}" novalidate>
    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
    <input type="hidden" name="accion" value="registrar">
    <input type="hidden" name="cliente" value="${cliente.codigo}">

    <div class="rejilla" style="grid-template-columns: minmax(0,2fr) minmax(260px,1fr); align-items:start">
        <div>
            <div class="tarjeta">
                <h2>2. Sabor de helado <span class="ayuda">(uno)</span></h2>
                <div class="productos">
                    <c:forEach items="${sabores}" var="p">
                        <label class="producto">
                            <input type="radio" name="sabor" value="${p.codigo}" data-precio="${p.precio}"
                                   data-nombre="Helado de <c:out value='${p.descripcion}'/>" ${p.codigo == selSabor ? 'checked' : ''}>
                            <img src="${ctx}/carta/sabores/${p.imagen}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
                            <span class="nombre"><c:out value="${p.descripcion}"/></span>
                            <span class="precio">$ <fmt:formatNumber value="${p.precio}" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </label>
                    </c:forEach>
                </div>
            </div>
            <div class="tarjeta">
                <h2>3. Tipo de cono <span class="ayuda">(uno)</span></h2>
                <div class="productos">
                    <c:forEach items="${conos}" var="p">
                        <label class="producto">
                            <input type="radio" name="cono" value="${p.codigo}" data-precio="${p.precio}"
                                   data-nombre="Cono <c:out value='${p.descripcion}'/>" ${p.codigo == selCono ? 'checked' : ''}>
                            <img src="${ctx}/carta/conos/${p.imagen}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
                            <span class="nombre"><c:out value="${p.descripcion}"/></span>
                            <span class="precio">$ <fmt:formatNumber value="${p.precio}" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </label>
                    </c:forEach>
                </div>
            </div>
            <div class="tarjeta">
                <h2>4. Complementos <span class="ayuda">(opcionales)</span></h2>
                <div class="productos">
                    <c:forEach items="${complementos}" var="p">
                        <label class="producto">
                            <input type="checkbox" name="complementos" value="${p.codigo}" data-precio="${p.precio}"
                                   data-nombre="<c:out value='${p.descripcion}'/>" ${selComp.contains(p.codigo) ? 'checked' : ''}>
                            <img src="${ctx}/carta/complementos/${p.imagen}" alt="" onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
                            <span class="nombre"><c:out value="${p.descripcion}"/></span>
                            <span class="precio">$ <fmt:formatNumber value="${p.precio}" minFractionDigits="2" maxFractionDigits="2"/></span>
                        </label>
                    </c:forEach>
                </div>
            </div>
        </div>

        <aside class="tarjeta pegajoso">
            <h2>Total a pagar</h2>
            <p id="vElegidos" class="ayuda">Nada seleccionado</p>
            <table class="totales">
                <tr><td>Subtotal</td><td id="vSubtotal">$ 0,00</td></tr>
                <tr><td>IVA <fmt:formatNumber value="${tarifaIva}" type="percent"/></td><td id="vIva">$ 0,00</td></tr>
                <tr class="total"><td>Total</td><td id="vTotal">$ 0,00</td></tr>
            </table>
            <p class="ayuda">El valor final se calcula en el servidor con los precios vigentes.</p>
            <button class="btn" type="submit" style="width:100%">Confirmar pedido</button>
        </aside>
    </div>
</form>
</c:if>
<%@ include file="plantilla/pie.jspf" %>
