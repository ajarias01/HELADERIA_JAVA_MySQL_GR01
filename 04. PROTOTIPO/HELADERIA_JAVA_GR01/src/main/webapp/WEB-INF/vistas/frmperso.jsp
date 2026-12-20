<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Personas"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Personas</h1>

<div class="tarjeta no-imprimir">
    <div class="fila">
        <form method="get" action="${ctx}/persona" style="flex:1 1 320px; display:flex; gap:.6rem; align-items:flex-end">
            <div style="flex:1"><label for="q">Buscar por nombre, apellido, cédula o código</label>
                <input type="text" id="q" name="q" maxlength="50" value="<c:out value='${q}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </form>
        <a class="btn menta" href="${ctx}/persona?nuevo">+ Nueva persona</a>
    </div>
</div>

<c:if test="${nuevo or not empty persona}">
    <form class="tarjeta" id="frmPersona" method="post" enctype="multipart/form-data"
          action="${ctx}/persona?csrf=${sessionScope.csrf}" novalidate>
        <h2>${nuevo ? 'Nueva persona' : 'Editar persona'} <c:if test="${not nuevo}"><span class="ayuda">${persona.codigo}</span></c:if></h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="esNuevo" value="${nuevo ? 'true' : 'false'}">
        <input type="hidden" name="codigo" value="<c:out value='${persona.codigo}'/>">
        <div class="cliente" style="margin-bottom:.5rem">
            <img id="vistaFoto" alt="Fotografía"
                 src="${empty persona ? ctx.concat('/img/default.png') : ctx.concat('/foto/').concat(persona.foto)}">
            <div>
                <label for="foto">Fotografía <span class="ayuda">(opcional)</span></label>
                <input type="file" id="foto" name="foto" accept=".jpg,.jpeg,.png,image/jpeg,image/png">
                <p class="ayuda">JPG, JPEG o PNG de hasta 5 MB.</p>
            </div>
        </div>
        <div class="rejilla">
            <div><label for="nombres">Nombres</label>
                <input type="text" id="nombres" name="nombres" maxlength="50" value="<c:out value='${persona.nombres}'/>"></div>
            <div><label for="apellidos">Apellidos</label>
                <input type="text" id="apellidos" name="apellidos" maxlength="50" value="<c:out value='${persona.apellidos}'/>"></div>
            <div>
                <label for="tipoDocumento">Documento</label>
                <select id="tipoDocumento" name="tipoDocumento">
                    <c:forEach items="${tiposDocumento}" var="t">
                        <option value="${t.codigo}" ${t.codigo == (empty persona ? 'C' : persona.tipoDocumento()) ? 'selected' : ''}><c:out value="${t.descripcion}"/></option>
                    </c:forEach>
                </select>
            </div>
            <div id="bloqueNumero">
                <label for="numeroDocumento">Número</label>
                <input type="text" id="numeroDocumento" name="numeroDocumento" maxlength="15" autocomplete="off"
                       value="<c:out value='${persona.numeroDocumento()}'/>">
                <p class="ayuda" id="ayudaNumero"></p>
            </div>
            <div><label for="fechaNacimiento">Fecha de nacimiento</label>
                <input type="date" id="fechaNacimiento" name="fechaNacimiento" value="${persona.fechaNacimiento}"></div>
            <div><label for="email">Correo electrónico <span class="ayuda">(opcional)</span></label>
                <input type="email" id="email" name="email" maxlength="50" value="<c:out value='${persona.email}'/>"></div>
            <div>
                <label for="genero">Género</label>
                <select id="genero" name="genero">
                    <option value="">— Seleccione —</option>
                    <c:forEach items="${generos}" var="g"><option value="${g.codigo}" ${g.codigo == persona.genero ? 'selected' : ''}><c:out value="${g.descripcion}"/></option></c:forEach>
                </select>
            </div>
            <div>
                <label for="estadoCivil">Estado civil</label>
                <select id="estadoCivil" name="estadoCivil">
                    <option value="">— Seleccione —</option>
                    <c:forEach items="${civiles}" var="e"><option value="${e.codigo}" ${e.codigo == persona.estadoCivil ? 'selected' : ''}><c:out value="${e.descripcion}"/></option></c:forEach>
                </select>
            </div>
            <div><label for="cargas">Cargas familiares</label>
                <input type="number" id="cargas" name="cargas" min="0" max="99" value="${empty persona ? 0 : persona.cargasFamiliares}"></div>
            <div style="display:flex; align-items:end">
                <label style="display:flex; gap:.5rem; align-items:center; font-weight:400">
                    <input type="checkbox" name="discapacidad" value="S" ${persona.discapacidad ? 'checked' : ''}> Tiene discapacidad
                </label>
            </div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar</button>
            <a class="btn sec" href="${ctx}/persona">Cancelar</a>
        </p>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} persona(s)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay personas${empty q ? '' : ' con ese filtro'}.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Foto</th><th>Código</th><th>Nombre</th><th>Documento</th><th>Género</th><th>Correo</th><th>Usuario</th><th>Estado</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="p">
                        <tr>
                            <td><img src="${ctx}/foto/${p.foto}" alt="" width="40" height="40" style="object-fit:cover;border-radius:50%"
                                     onerror="this.onerror=null;this.src='${ctx}/img/default.png'"></td>
                            <td>${p.codigo}</td>
                            <td><strong><c:out value="${p.apellidos}"/></strong> <c:out value="${p.nombres}"/></td>
                            <td>${p.documento()}</td>
                            <td><c:out value="${p.generoDescripcion}"/></td>
                            <td><c:out value="${p.email}"/></td>
                            <td>${p.conUsuario ? 'Sí' : 'No'}</td>
                            <td><span class="etiqueta ${p.estado}">${p.activa() ? 'Activa' : 'Inactiva'}</span></td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/persona?editar=${p.codigo}">Editar</a>
                                <form method="post" action="${ctx}/persona"
                                      ${p.activa() ? "data-confirmar=\"¿Inactivar a esta persona?\"" : ''}>
                                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="estado">
                                    <input type="hidden" name="codigo" value="${p.codigo}">
                                    <input type="hidden" name="estado" value="${p.activa() ? 'I' : 'A'}">
                                    <button class="btn chico ${p.activa() ? 'peligro' : 'menta'}" type="submit">${p.activa() ? 'Inactivar' : 'Reactivar'}</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <p class="ayuda">Las personas no se eliminan: se inactivan. Una persona inactiva no puede recibir un usuario nuevo.</p>
        </c:otherwise>
    </c:choose>
</div>
<script>
    (function () {
        var f = document.getElementById('frmPersona');
        if (!f) return;
        var inFoto = f.querySelector('[name=foto]'), vista = document.getElementById('vistaFoto');
        inFoto.addEventListener('change', function () { if (inFoto.files[0]) vista.src = URL.createObjectURL(inFoto.files[0]); });
        enlazarDocumento(f);
        f.addEventListener('submit', function (ev) {
            var e = [], letras = /^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]{2,50}$/;
            if (!letras.test(f.nombres.value.trim())) e.push('Los nombres son obligatorios: solo letras y espacios.');
            if (!letras.test(f.apellidos.value.trim())) e.push('Los apellidos son obligatorios: solo letras y espacios.');
            var d = validarDocumento(f.tipoDocumento.value, f.numeroDocumento.value.trim());
            if (d) e.push(d);
            if (!f.fechaNacimiento.value) e.push('La fecha de nacimiento es obligatoria.');
            if (!f.genero.value) e.push('Seleccione el género.');
            if (!f.estadoCivil.value) e.push('Seleccione el estado civil.');
            var fo = inFoto.files[0];
            if (fo && !/\.(jpe?g|png)$/i.test(fo.name)) e.push('La fotografía debe ser JPG, JPEG o PNG.');
            if (fo && fo.size > 5 * 1024 * 1024) e.push('La fotografía no puede superar los 5 MB.');
            if (!mostrarErrores(f, e)) ev.preventDefault();
        });
    })();
</script>
<%@ include file="plantilla/pie.jspf" %>
