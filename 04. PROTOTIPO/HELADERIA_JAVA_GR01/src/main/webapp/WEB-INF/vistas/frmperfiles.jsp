<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Perfiles"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Perfiles</h1>

<div class="tarjeta no-imprimir">
    <div class="fila">
        <form method="get" action="${ctx}/perfiles" style="flex:1 1 320px; display:flex; gap:.6rem; align-items:flex-end">
            <div style="flex:1"><label for="q">Buscar por código o descripción</label>
                <input type="text" id="q" name="q" maxlength="50" value="<c:out value='${q}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </form>
        <a class="btn menta" href="${ctx}/perfiles?nuevo">+ Nuevo perfil</a>
    </div>
</div>

<c:if test="${nuevo or not empty perfil}">
    <form class="tarjeta" method="post" action="${ctx}/perfiles">
        <h2>${nuevo ? 'Nuevo perfil' : 'Editar perfil'}</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="esNuevo" value="${nuevo ? 'true' : 'false'}">
        <div class="rejilla">
            <div>
                <label for="codigo">Código</label>
                <input type="text" id="codigo" name="codigo" maxlength="8" style="text-transform:uppercase"
                       value="<c:out value='${perfil.codigo}'/>" ${nuevo ? '' : 'readonly'}>
                <p class="ayuda">${nuevo ? '8 caracteres: letras mayúsculas y números. Ej.: CAJA0001.' : 'El código no se puede modificar.'}</p>
            </div>
            <div>
                <label for="descripcion">Descripción</label>
                <input type="text" id="descripcion" name="descripcion" maxlength="100" value="<c:out value='${perfil.descripcion}'/>">
            </div>
        </div>
        <label for="observacion">Observaciones <span class="ayuda">(opcional)</span></label>
        <input type="text" id="observacion" name="observacion" maxlength="500" value="<c:out value='${perfil.observacion}'/>">
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar</button>
            <a class="btn sec" href="${ctx}/perfiles">Cancelar</a>
        </p>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} perfil(es)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay perfiles${empty q ? '' : ' con ese filtro'}.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Código</th><th>Descripción</th><th>Usuarios</th><th>Opciones</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="p">
                        <tr>
                            <td><strong>${p.codigo}</strong></td>
                            <td><c:out value="${p.descripcion}"/></td>
                            <td class="num">${p.usuarios}</td>
                            <td class="num">${p.opciones}</td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/perfiles?editar=${p.codigo}">Editar</a>
                                <c:if test="${s.puede('3P3')}"><a class="btn chico sec" href="${ctx}/perfiles?opciones&amp;perfil=${p.codigo}">Opciones</a></c:if>
                                <c:if test="${not p.conHistorial}">
                                    <form method="post" action="${ctx}/perfiles" data-confirmar="¿Eliminar el perfil ${p.codigo}?">
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="codigo" value="${p.codigo}">
                                        <button class="btn chico peligro" type="submit">Eliminar</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <p class="ayuda">Un perfil con usuarios u opciones (actuales o pasadas) no se elimina, para conservar el historial.</p>
        </c:otherwise>
    </c:choose>
</div>
<%@ include file="plantilla/pie.jspf" %>
