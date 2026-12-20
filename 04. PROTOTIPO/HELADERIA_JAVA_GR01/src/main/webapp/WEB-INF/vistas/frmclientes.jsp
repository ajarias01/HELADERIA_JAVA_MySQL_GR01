<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Clientes"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Clientes</h1>

<form class="tarjeta no-imprimir" method="get" action="${ctx}/clientes">
    <input type="hidden" name="volver" value="<c:out value='${volver}'/>">
    <div class="fila">
        <div><label for="doc">Cédula, pasaporte o código</label>
            <input type="text" id="doc" name="doc" maxlength="15" value="<c:out value='${doc}'/>"></div>
        <div><label for="nombre">Nombre o apellido</label>
            <input type="text" id="nombre" name="nombre" maxlength="60" value="<c:out value='${nombre}'/>"></div>
        <div><label for="estado">Estado</label>
            <select id="estado" name="estado">
                <option value="">Todos</option>
                <option value="A" ${estado == 'A' ? 'selected' : ''}>Activos</option>
                <option value="I" ${estado == 'I' ? 'selected' : ''}>Inactivos</option>
            </select></div>
        <button class="btn sec" type="submit">Filtrar</button>
        <a class="btn sec" href="${ctx}/clientes">Limpiar</a>
        <a class="btn menta" href="${ctx}/clientes?nuevo&amp;volver=<c:out value='${volver}'/>">+ Nuevo cliente</a>
    </div>
</form>

<c:if test="${nuevo or not empty cliente}">
    <form class="tarjeta" id="frmCliente" method="post" enctype="multipart/form-data"
          action="${ctx}/clientes?csrf=${sessionScope.csrf}" data-nuevo="${nuevo ? 'true' : 'false'}" novalidate>
        <h2>${nuevo ? 'Registrar cliente nuevo' : 'Editar cliente'}
            <c:if test="${not nuevo}"><span class="ayuda">${cliente.codigo}</span></c:if></h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="esNuevo" value="${nuevo ? 'true' : 'false'}">
        <input type="hidden" name="codigo" value="<c:out value='${cliente.codigo}'/>">
        <input type="hidden" name="volver" value="<c:out value='${volver}'/>">
        <div class="cliente" style="margin-bottom:.5rem">
            <img id="vistaFoto" alt="Foto del cliente"
                 src="${empty cliente ? ctx.concat('/img/default.png') : ctx.concat('/foto/').concat(cliente.foto)}">
            <div>
                <label for="foto">Fotografía ${nuevo ? '(obligatoria)' : '(solo si desea cambiarla)'}</label>
                <input type="file" id="foto" name="foto" accept=".jpg,.jpeg,.png,image/jpeg,image/png">
                <p class="ayuda">JPG, JPEG o PNG de hasta 5 MB.</p>
            </div>
        </div>
        <div class="rejilla">
            <div>
                <label for="tipoDocumento">Documento</label>
                <select id="tipoDocumento" name="tipoDocumento">
                    <c:forEach items="${tiposDocumento}" var="t">
                        <option value="${t.codigo}" ${t.codigo == (empty cliente ? 'C' : cliente.tipoDocumento) ? 'selected' : ''}><c:out value="${t.descripcion}"/></option>
                    </c:forEach>
                </select>
            </div>
            <div id="bloqueNumero">
                <label for="numeroDocumento">Número</label>
                <input type="text" id="numeroDocumento" name="numeroDocumento" maxlength="15" autocomplete="off"
                       value="<c:out value='${cliente.numeroDocumento}'/>">
                <p class="ayuda" id="ayudaNumero"></p>
            </div>
            <div><label for="email">Correo electrónico</label>
                <input type="email" id="email" name="email" maxlength="100" value="<c:out value='${cliente.email}'/>"></div>
            <div><label for="nombres">Nombres</label>
                <input type="text" id="nombres" name="nombres" maxlength="60" value="<c:out value='${cliente.nombres}'/>"></div>
            <div><label for="apellidos">Apellidos</label>
                <input type="text" id="apellidos" name="apellidos" maxlength="60" value="<c:out value='${cliente.apellidos}'/>"></div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">${nuevo ? 'Registrar cliente' : 'Guardar cambios'}</button>
            <a class="btn sec" href="${ctx}/clientes">Cancelar</a>
        </p>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} cliente(s)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay clientes con esos filtros.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Foto</th><th>Código</th><th>Cliente</th><th>Documento</th><th>Correo</th><th>Estado</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="cl">
                        <tr>
                            <td><img src="${ctx}/foto/${cl.foto}" alt="" width="40" height="40" style="object-fit:cover;border-radius:50%"
                                     onerror="this.onerror=null;this.src='${ctx}/img/default.png'"></td>
                            <td>${cl.codigo}</td>
                            <td><strong><c:out value="${cl.apellidos}"/></strong> <c:out value="${cl.nombres}"/></td>
                            <td>${cl.documento()}</td>
                            <td><c:out value="${cl.email}"/></td>
                            <td><span class="etiqueta ${cl.estado}">${cl.activo() ? 'Activo' : 'Inactivo'}</span></td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/clientes?editar=${cl.codigo}">Editar</a>
                                <c:if test="${cl.activo() and s.puede('2P1')}">
                                    <a class="btn chico menta" href="${ctx}/pedidos?nuevo&amp;cliente=${cl.codigo}">Pedido</a>
                                </c:if>
                                <c:if test="${s.puede('2B1')}">
                                    <form method="post" action="${ctx}/clientes"
                                          ${cl.activo() ? "data-confirmar=\"¿Inactivar a este cliente? No podrá registrar pedidos nuevos, pero se conserva su historial.\"" : ''}>
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="accion" value="estado">
                                        <input type="hidden" name="codigo" value="${cl.codigo}">
                                        <input type="hidden" name="estado" value="${cl.activo() ? 'I' : 'A'}">
                                        <button class="btn chico ${cl.activo() ? 'peligro' : 'menta'}" type="submit">${cl.activo() ? 'Inactivar' : 'Reactivar'}</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <p class="ayuda">Los clientes no se eliminan: se inactivan para conservar sus pedidos anteriores.</p>
        </c:otherwise>
    </c:choose>
</div>
<%@ include file="plantilla/pie.jspf" %>
