<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Usuarios"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Usuarios</h1>

<c:if test="${not empty sessionScope.credenciales}">
    <div class="credenciales" role="alert">
        <h2>Credenciales generadas</h2>
        <p>Entréguelas a su titular. La clave es <strong>temporal</strong> y solo se muestra ahora: no se puede volver a consultar.</p>
        <dl>
            <dt>Usuario</dt><dd><code id="credLogin"><c:out value="${sessionScope.credenciales.login}"/></code></dd>
            <dt>Clave temporal</dt><dd><code id="credClave"><c:out value="${sessionScope.credenciales.clave}"/></code></dd>
        </dl>
        <button class="btn chico sec" type="button" id="copiarCred">Copiar</button>
    </div>
    <c:remove var="credenciales" scope="session"/>
</c:if>

<div class="tarjeta no-imprimir">
    <div class="fila">
        <form method="get" action="${ctx}/usuarios" style="flex:1 1 320px; display:flex; gap:.6rem; align-items:flex-end">
            <div style="flex:1"><label for="q">Buscar por login o nombre</label>
                <input type="text" id="q" name="q" maxlength="50" value="<c:out value='${q}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </form>
        <a class="btn menta" href="${ctx}/usuarios?nuevo">+ Nuevo usuario</a>
    </div>
</div>

<c:if test="${nuevo}">
    <form class="tarjeta" id="frmUsuario" method="post" action="${ctx}/usuarios" autocomplete="off">
        <h2>Nuevo usuario</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="esNuevo" value="true">
        <div style="max-width:520px">
            <label for="persona">Persona</label>
            <select id="persona" name="persona">
                <option value="">— Seleccione —</option>
                <c:forEach items="${personas}" var="p">
                    <option value="${p.codigo}" ${p.codigo == persona ? 'selected' : ''}><c:out value="${p.descripcion}"/></option>
                </c:forEach>
            </select>
            <p class="ayuda">Solo aparecen personas activas que aún no tienen usuario.</p>
        </div>
        <p class="ayuda">El sistema genera automáticamente el <strong>usuario</strong> (inicial del nombre + primer apellido),
            una <strong>clave temporal</strong> y el <strong>pie de firma</strong> (nombre y apellido de la persona).</p>
        <p style="margin-top:1rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Crear usuario</button>
            <a class="btn sec" href="${ctx}/usuarios">Cancelar</a>
        </p>
    </form>
</c:if>

<c:if test="${not nuevo and not empty usuario}">
    <form class="tarjeta" id="frmUsuario" method="post" action="${ctx}/usuarios" autocomplete="off">
        <h2>Editar usuario «<c:out value="${usuario.login}"/>»</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="esNuevo" value="false">
        <input type="hidden" name="login" value="<c:out value='${usuario.login}'/>">
        <div class="rejilla">
            <div><label>Persona</label><input type="text" value="<c:out value='${usuario.persona}'/>" readonly>
                <p class="ayuda">El pie de firma de este usuario es su nombre y apellido.</p></div>
            <div><label>Usuario</label><input type="text" value="<c:out value='${usuario.login}'/>" readonly>
                <p class="ayuda">El usuario y la persona no se pueden modificar.</p></div>
            <div>
                <label for="estado">Estado</label>
                <select id="estado" name="estado">
                    <c:forEach items="${estados}" var="e">
                        <option value="${e.codigo}" ${e.codigo == usuario.estado ? 'selected' : ''}><c:out value="${e.descripcion}"/></option>
                    </c:forEach>
                </select>
                <p class="ayuda">Solo un usuario Activo puede ingresar. Al reactivar un bloqueado se reinician sus intentos.</p>
            </div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar cambios</button>
            <a class="btn sec" href="${ctx}/usuarios">Cancelar</a>
            <c:if test="${s.puede('3P2')}"><a class="btn menta" href="${ctx}/asignacion?usuario=${usuario.login}">Asignar perfiles</a></c:if>
        </p>
    </form>

    <form class="tarjeta" method="post" action="${ctx}/usuarios"
          data-confirmar="¿Restablecer la clave de «${usuario.login}»? Su clave actual dejará de servir y se generará una temporal.">
        <h2>Restablecer clave</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="restablecer">
        <input type="hidden" name="login" value="<c:out value='${usuario.login}'/>">
        <p class="ayuda">El sistema genera una clave temporal nueva y se la muestra una sola vez. El usuario tendrá que cambiarla
            al ingresar; sus perfiles se conservan.</p>
        <button class="btn peligro" type="submit">Generar nueva clave temporal</button>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} usuario(s)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay usuarios${empty q ? '' : ' con ese filtro'}.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Usuario</th><th>Persona</th><th>Perfiles vigentes</th><th>Estado</th><th>Clave</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="u">
                        <tr>
                            <td><strong><c:out value="${u.login}"/></strong></td>
                            <td><c:out value="${u.persona}"/></td>
                            <td><c:out value="${u.perfiles}"/></td>
                            <td><span class="etiqueta ${u.estado == 'A' ? 'A' : 'I'}">${u.estadoTexto()}</span></td>
                            <td>${u.temporal ? 'Temporal' : 'Propia'}</td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/usuarios?editar=${u.login}">Editar</a>
                                <c:if test="${s.puede('3P2')}"><a class="btn chico sec" href="${ctx}/asignacion?usuario=${u.login}">Perfiles</a></c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
    (function () {
        var b = document.getElementById('copiarCred');
        if (!b) return;
        b.addEventListener('click', function () {
            var t = 'Usuario: ' + document.getElementById('credLogin').textContent + '\nClave temporal: ' + document.getElementById('credClave').textContent;
            if (navigator.clipboard) navigator.clipboard.writeText(t).then(function () { b.textContent = 'Copiado'; });
        });
    })();
</script>
<%@ include file="plantilla/pie.jspf" %>
