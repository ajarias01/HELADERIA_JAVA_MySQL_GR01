<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="${tituloPlural}"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1><c:out value="${tituloPlural}"/></h1>

<div class="tarjeta no-imprimir">
    <div class="fila">
        <form method="get" action="${ctx}/${ruta}" style="flex:1 1 320px; display:flex; gap:.6rem; align-items:flex-end">
            <div style="flex:1"><label for="q">Buscar por código o descripción</label>
                <input type="text" id="q" name="q" maxlength="50" value="<c:out value='${q}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </form>
        <a class="btn menta" href="${ctx}/${ruta}?nuevo">+ Nuevo</a>
    </div>
</div>

<c:if test="${nuevo or not empty producto}">
    <form class="tarjeta" id="frmCarta" method="post" enctype="multipart/form-data"
          action="${ctx}/${ruta}?csrf=${sessionScope.csrf}" data-nuevo="${nuevo ? 'true' : 'false'}" novalidate>
        <h2>${nuevo ? 'Nuevo ' : 'Editar '}<c:out value="${singular}"/></h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="esNuevo" value="${nuevo ? 'true' : 'false'}">
        <div class="cliente" style="margin-bottom:.5rem">
            <img id="vistaImagen" style="border-radius:12px" alt="Imagen"
                 src="${empty producto ? ctx.concat('/img/default.png') : ctx.concat('/carta/').concat(ruta).concat('/').concat(producto.imagen)}"
                 onerror="this.onerror=null;this.src='${ctx}/img/default.png'">
            <div>
                <label for="imagen">Imagen <span class="ayuda">${nuevo ? '(opcional)' : '(solo si desea cambiarla)'}</span></label>
                <input type="file" id="imagen" name="imagen" accept=".jpg,.jpeg,.png,image/jpeg,image/png">
                <p class="ayuda">JPG, JPEG o PNG de hasta 5 MB.</p>
            </div>
        </div>
        <div class="rejilla">
            <div>
                <label for="codigo">Código</label>
                <input type="text" id="codigo" name="codigo" maxlength="3" style="text-transform:uppercase"
                       value="<c:out value='${producto.codigo}'/>" ${nuevo ? '' : 'readonly'}>
                <p class="ayuda">${nuevo ? '3 letras mayúsculas, único.' : 'El código no se puede modificar.'}</p>
            </div>
            <div>
                <label for="descripcion">Descripción</label>
                <input type="text" id="descripcion" name="descripcion" maxlength="50" value="<c:out value='${producto.descripcion}'/>">
            </div>
            <div>
                <label for="precio">Precio (USD)</label>
                <input type="text" id="precio" name="precio" inputmode="decimal" maxlength="7"
                       value="<c:out value='${not empty precioTexto ? precioTexto : (empty producto ? "" : producto.precio)}'/>">
                <p class="ayuda">Mayor que 0, máximo 2 decimales. No cambia los pedidos ya registrados.</p>
            </div>
            <div>
                <label for="estado">Estado</label>
                <select id="estado" name="estado">
                    <c:forEach items="${estados}" var="e">
                        <option value="${e.codigo}" ${(empty producto ? 'A' : producto.estado) == e.codigo ? 'selected' : ''}><c:out value="${e.descripcion}"/></option>
                    </c:forEach>
                </select>
            </div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar</button>
            <a class="btn sec" href="${ctx}/${ruta}">Cancelar</a>
        </p>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} registro(s)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay registros${empty q ? '' : ' con ese filtro'}.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Imagen</th><th>Código</th><th>Descripción</th><th>Precio</th><th>Estado</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="p">
                        <tr>
                            <td><img src="${ctx}/carta/${ruta}/${p.imagen}" alt="" width="48" height="48"
                                     style="object-fit:cover;border-radius:8px"
                                     onerror="this.onerror=null;this.src='${ctx}/img/default.png'"></td>
                            <td><strong>${p.codigo}</strong></td>
                            <td><c:out value="${p.descripcion}"/></td>
                            <td class="num">$ <fmt:formatNumber value="${p.precio}" minFractionDigits="2" maxFractionDigits="2"/></td>
                            <td><span class="etiqueta ${p.estado}">${p.activo() ? 'Activo' : 'Inactivo'}</span></td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/${ruta}?editar=${p.codigo}">Editar</a>
                                <form method="post" action="${ctx}/${ruta}"
                                      ${p.activo() ? "data-confirmar=\"¿Inactivar este registro? Dejará de aparecer en los pedidos nuevos.\"" : ''}>
                                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="estado">
                                    <input type="hidden" name="codigo" value="${p.codigo}">
                                    <input type="hidden" name="estado" value="${p.activo() ? 'I' : 'A'}">
                                    <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                    <button class="btn chico ${p.activo() ? 'peligro' : 'menta'}" type="submit">${p.activo() ? 'Inactivar' : 'Reactivar'}</button>
                                </form>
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
