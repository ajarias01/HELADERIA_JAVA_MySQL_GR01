<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Asignar usuario a perfil"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Asignar usuario a perfil</h1>

<div class="rejilla">
    <form class="tarjeta no-imprimir" method="get" action="${ctx}/asignacion">
        <h2>Por perfil</h2>
        <div class="fila">
            <div>
                <label for="perfilQ">Perfil</label>
                <select id="perfilQ" name="perfil">
                    <option value="">— Seleccione —</option>
                    <c:forEach items="${perfilesTodos}" var="p">
                        <option value="${p.codigo}" ${p.codigo == perfilConsultado ? 'selected' : ''}>${p.codigo} · <c:out value="${p.descripcion}"/></option>
                    </c:forEach>
                </select>
            </div>
            <button class="btn" type="submit">Ver usuarios</button>
        </div>
        <p class="ayuda">Asigne o elimine varios usuarios a la vez.</p>
    </form>
    <form class="tarjeta no-imprimir" method="get" action="${ctx}/asignacion">
        <h2>Por usuario</h2>
        <div class="fila">
            <div>
                <label for="usuario">Usuario</label>
                <select id="usuario" name="usuario">
                    <option value="">— Seleccione —</option>
                    <c:forEach items="${usuarios}" var="u">
                        <option value="${u.login}" ${u.login == seleccionado.login ? 'selected' : ''}><c:out value="${u.login}"/> · <c:out value="${u.persona}"/></option>
                    </c:forEach>
                </select>
            </div>
            <button class="btn sec" type="submit">Ver perfiles</button>
        </div>
        <p class="ayuda">Vea y modifique los perfiles de una sola persona.</p>
    </form>
</div>

<c:if test="${not empty perfilConsultado}">
    <form class="tarjeta" id="frmDual" method="post" action="${ctx}/asignacion">
        <h2>Usuarios del perfil ${perfilConsultado}</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="perfil" value="${perfilConsultado}">
        <div class="dual">
            <section class="dual-col" data-lista="disp">
                <header>
                    <label class="dual-titulo"><input type="checkbox" data-todos> Disponibles <span class="dual-cuenta" data-cuenta></span></label>
                    <input type="search" class="dual-filtro" placeholder="Filtrar…" aria-label="Filtrar disponibles">
                </header>
                <ul class="dual-lista">
                    <c:forEach items="${disponiblesPerfil}" var="u">
                        <li><label><input type="checkbox" name="disp" value="<c:out value='${u.login}'/>">
                            <strong><c:out value="${u.login}"/></strong> <span class="ayuda"><c:out value="${u.persona}"/></span></label></li>
                    </c:forEach>
                </ul>
                <p class="dual-vacio ayuda" ${empty disponiblesPerfil ? '' : 'hidden'}>No hay usuarios activos disponibles.</p>
            </section>

            <div class="dual-botones">
                <button class="btn menta" type="submit" name="accion" value="asignarSel" data-necesita="disp">Asignar seleccionados ›</button>
                <button class="btn menta" type="submit" name="accion" value="asignarTodos" data-lista-no-vacia="disp"
                        data-confirmar-btn="¿Asignar el perfil ${perfilConsultado} a TODOS los usuarios disponibles?">Asignar todos »</button>
                <button class="btn peligro" type="submit" name="accion" value="retirarSel" data-necesita="asig"
                        data-confirmar-btn="¿Eliminar del perfil ${perfilConsultado} a los usuarios seleccionados?">‹ Eliminar seleccionados</button>
                <button class="btn peligro" type="submit" name="accion" value="retirarTodos" data-lista-no-vacia="asig"
                        data-confirmar-btn="¿Eliminar del perfil ${perfilConsultado} a TODOS sus usuarios?">« Eliminar todos</button>
            </div>

            <section class="dual-col" data-lista="asig">
                <header>
                    <label class="dual-titulo"><input type="checkbox" data-todos> Asignados <span class="dual-cuenta" data-cuenta></span></label>
                    <input type="search" class="dual-filtro" placeholder="Filtrar…" aria-label="Filtrar asignados">
                </header>
                <ul class="dual-lista">
                    <c:forEach items="${usuariosDelPerfil}" var="u">
                        <li><label><input type="checkbox" name="asig" value="<c:out value='${u.login}'/>">
                            <strong><c:out value="${u.login}"/></strong> <span class="ayuda"><c:out value="${u.persona}"/></span>
                            <c:if test="${not u.activo()}"><span class="etiqueta I">${u.estadoTexto()}</span></c:if></label></li>
                    </c:forEach>
                </ul>
                <p class="dual-vacio ayuda" ${empty usuariosDelPerfil ? '' : 'hidden'}>Ningún usuario tiene este perfil.</p>
            </section>
        </div>
        <p class="ayuda" style="margin-top:.8rem">«Eliminar» retira el perfil con la fecha de hoy y conserva el historial; el usuario no se borra.
            Solo se asignan usuarios activos.</p>
    </form>
    <script src="${ctx}/js/dual.js" defer></script>
</c:if>

<c:if test="${not empty seleccionado}">
    <div class="tarjeta">
        <h2>Perfiles de «<c:out value="${seleccionado.login}"/>» · <c:out value="${seleccionado.persona}"/>
            <span class="etiqueta ${seleccionado.estado == 'A' ? 'A' : 'I'}">${seleccionado.estadoTexto()}</span></h2>
        <c:if test="${not seleccionado.activo()}"><p class="ayuda">Solo se asignan perfiles a usuarios activos.</p></c:if>

        <h2 style="margin-top:1rem">Vigentes</h2>
        <c:choose>
            <c:when test="${empty vigentes}"><p class="ayuda">No tiene perfiles vigentes: no puede usar ninguna opción.</p></c:when>
            <c:otherwise>
                <div class="tabla-scroll"><table class="datos">
                    <thead><tr><th>Perfil</th><th>Descripción</th><th>Desde</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${vigentes}" var="a">
                        <tr>
                            <td><strong>${a.perfil}</strong></td><td><c:out value="${a.descripcion}"/></td><td>${a.desdeTexto()}</td>
                            <td>
                                <form method="post" action="${ctx}/asignacion" data-confirmar="¿Retirar el perfil ${a.perfil} a ${seleccionado.login}?">
                                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="retirar">
                                    <input type="hidden" name="usuario" value="<c:out value='${seleccionado.login}'/>">
                                    <input type="hidden" name="perfil" value="${a.perfil}">
                                    <button class="btn chico peligro" type="submit">Retirar</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table></div>
            </c:otherwise>
        </c:choose>

        <c:if test="${seleccionado.activo()}">
            <h2 style="margin-top:1.2rem">Disponibles para asignar</h2>
            <c:choose>
                <c:when test="${empty disponibles}"><p class="ayuda">Ya tiene todos los perfiles.</p></c:when>
                <c:otherwise>
                    <div class="tabla-scroll"><table class="datos">
                        <thead><tr><th>Perfil</th><th>Descripción</th><th></th></tr></thead>
                        <tbody>
                        <c:forEach items="${disponibles}" var="p">
                            <tr>
                                <td><strong>${p.codigo}</strong></td><td><c:out value="${p.descripcion}"/></td>
                                <td>
                                    <form method="post" action="${ctx}/asignacion">
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="accion" value="asignar">
                                        <input type="hidden" name="usuario" value="<c:out value='${seleccionado.login}'/>">
                                        <input type="hidden" name="perfil" value="${p.codigo}">
                                        <button class="btn chico menta" type="submit">Asignar</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table></div>
                </c:otherwise>
            </c:choose>
        </c:if>

        <c:if test="${not empty retirados}">
            <h2 style="margin-top:1.2rem">Historial de perfiles retirados</h2>
            <div class="tabla-scroll"><table class="datos">
                <thead><tr><th>Perfil</th><th>Asignado</th><th>Retirado</th></tr></thead>
                <tbody>
                <c:forEach items="${retirados}" var="a">
                    <tr><td>${a.perfil}</td><td>${a.desdeTexto()}</td><td>${a.retiroTexto()}</td></tr>
                </c:forEach>
                </tbody>
            </table></div>
        </c:if>
    </div>
</c:if>

<%@ include file="plantilla/pie.jspf" %>
