<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Clientes"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Clientes</h1>

<div class="rejilla">
    <form class="tarjeta" method="get" action="${ctx}/clientes" data-valida-cedula>
        <h2>Buscar por cédula</h2>
        <input type="hidden" name="volver" value="<c:out value='${volver}'/>">
        <div class="fila">
            <div><label for="bCedula">Cédula</label>
                <input type="text" id="bCedula" name="cedula" maxlength="10" inputmode="numeric" pattern="\d{10}"
                       required value="<c:out value='${cedula}'/>"></div>
            <button class="btn" type="submit">Buscar</button>
        </div>
        <p class="ayuda">Si la cédula no existe se abre el registro del cliente nuevo.</p>
    </form>
    <form class="tarjeta" method="get" action="${ctx}/clientes">
        <h2>Buscar por apellido o nombre</h2>
        <div class="fila">
            <div><label for="bApellido">Texto</label>
                <input type="text" id="bApellido" name="apellido" maxlength="60" required value="<c:out value='${apellido}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </div>
    </form>
</div>

<c:if test="${lista != null}">
    <div class="tarjeta">
        <h2>Resultados (${lista.size()})</h2>
        <c:choose>
            <c:when test="${empty lista}"><p class="ayuda">No se encontraron clientes.</p></c:when>
            <c:otherwise>
                <div class="tabla-scroll">
                    <table class="datos">
                        <thead><tr><th>Cédula</th><th>Apellidos</th><th>Nombres</th><th>Correo</th><th>Estado</th><th></th></tr></thead>
                        <tbody>
                        <c:forEach items="${lista}" var="cl">
                            <tr>
                                <td>${cl.cedula}</td>
                                <td><c:out value="${cl.apellidos}"/></td>
                                <td><c:out value="${cl.nombres}"/></td>
                                <td><c:out value="${cl.email}"/></td>
                                <td><span class="etiqueta ${cl.estado}">${cl.activo() ? 'Activo' : 'Inactivo'}</span></td>
                                <td><a class="btn chico sec" href="${ctx}/clientes?cedula=${cl.cedula}">Abrir</a></td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</c:if>

<c:if test="${nuevo or not empty cliente}">
    <form class="tarjeta" id="frmCliente" method="post" enctype="multipart/form-data"
          action="${ctx}/clientes?csrf=${sessionScope.csrf}" data-nuevo="${nuevo ? 'true' : 'false'}" novalidate>
        <h2>
            <c:choose>
                <c:when test="${nuevo}">Registrar cliente nuevo</c:when>
                <c:otherwise>Ficha del cliente
                    <span class="etiqueta ${cliente.estado}">${cliente.activo() ? 'Activo' : 'Inactivo'}</span></c:otherwise>
            </c:choose>
        </h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="volver" value="<c:out value='${volver}'/>">
        <div class="cliente" style="margin-bottom:.5rem">
            <img id="vistaFoto" alt="Foto del cliente"
                 src="${empty cliente ? ctx.concat('/img/default.png') : ctx.concat('/foto/').concat(cliente.foto)}">
            <div>
                <label for="foto">Fotografía ${nuevo ? '(obligatoria)' : '(opcional para cambiarla)'}</label>
                <input type="file" id="foto" name="foto" accept=".jpg,.jpeg,.png,image/jpeg,image/png">
                <p class="ayuda">JPG, JPEG o PNG de hasta 5 MB.</p>
            </div>
        </div>
        <div class="rejilla">
            <div>
                <label for="cedula">Cédula</label>
                <input type="text" id="cedula" name="cedula" maxlength="10" inputmode="numeric"
                       value="<c:out value='${empty cliente ? cedula : cliente.cedula}'/>" ${nuevo ? '' : 'readonly'}>
                <c:if test="${not nuevo}"><p class="ayuda">La cédula no se puede modificar.</p></c:if>
            </div>
            <div>
                <label for="email">Correo electrónico</label>
                <input type="email" id="email" name="email" maxlength="100" value="<c:out value='${cliente.email}'/>">
            </div>
            <div>
                <label for="nombres">Nombres</label>
                <input type="text" id="nombres" name="nombres" maxlength="60" value="<c:out value='${cliente.nombres}'/>">
            </div>
            <div>
                <label for="apellidos">Apellidos</label>
                <input type="text" id="apellidos" name="apellidos" maxlength="60" value="<c:out value='${cliente.apellidos}'/>">
            </div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">${nuevo ? 'Registrar cliente' : 'Guardar cambios'}</button>
            <c:if test="${not nuevo and cliente.activo() and s.puede('2P1')}">
                <a class="btn menta" href="${ctx}/pedidos?nuevo&amp;cedula=${cliente.cedula}">🍦 Registrar pedido para este cliente</a>
            </c:if>
        </p>
    </form>

    <c:if test="${not nuevo and s.puede('2B1')}">
        <form class="tarjeta" method="post" action="${ctx}/clientes"
              data-confirmar="${cliente.activo() ? '¿Inactivar a este cliente? No podrá registrar pedidos nuevos, pero se conserva su historial.' : '¿Reactivar a este cliente?'}">
            <input type="hidden" name="csrf" value="${sessionScope.csrf}">
            <input type="hidden" name="accion" value="estado">
            <input type="hidden" name="cedula" value="${cliente.cedula}">
            <input type="hidden" name="estado" value="${cliente.activo() ? 'I' : 'A'}">
            <h2>Estado del cliente</h2>
            <p class="ayuda">Los clientes no se eliminan: se inactivan para conservar sus pedidos anteriores.</p>
            <button class="btn ${cliente.activo() ? 'peligro' : 'menta'}" type="submit">${cliente.activo() ? 'Inactivar cliente' : 'Reactivar cliente'}</button>
        </form>
    </c:if>
</c:if>
<%@ include file="plantilla/pie.jspf" %>
