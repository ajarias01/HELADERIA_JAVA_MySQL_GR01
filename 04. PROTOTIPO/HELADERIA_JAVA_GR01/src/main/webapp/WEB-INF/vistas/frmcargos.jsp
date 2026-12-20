<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Cargos"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Cargos</h1>

<div class="tarjeta no-imprimir">
    <div class="fila">
        <form method="get" action="${ctx}/cargos" style="flex:1 1 420px; display:flex; gap:.6rem; align-items:flex-end; flex-wrap:wrap">
            <div style="flex:1 1 200px">
                <label for="dep">Departamento</label>
                <select id="dep" name="dep" onchange="this.form.submit()">
                    <option value="">Todos los departamentos</option>
                    <c:forEach items="${departamentos}" var="d">
                        <option value="${d.codigo}" ${d.codigo == dep ? 'selected' : ''}><c:out value="${d.descripcion}"/></option>
                    </c:forEach>
                </select>
            </div>
            <div style="flex:1 1 200px"><label for="q">Buscar por código o descripción</label>
                <input type="text" id="q" name="q" maxlength="50" value="<c:out value='${q}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </form>
        <a class="btn menta" href="${ctx}/cargos?nuevo&amp;dep=${dep}">+ Nuevo</a>
    </div>
</div>

<c:if test="${nuevo or not empty cargo}">
    <form class="tarjeta" method="post" action="${ctx}/cargos">
        <h2>${nuevo ? 'Nuevo cargo' : 'Editar cargo'}</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="esNuevo" value="${nuevo ? 'true' : 'false'}">
        <c:if test="${not nuevo}"><input type="hidden" name="departamento" value="<c:out value='${cargo.departamento}'/>"></c:if>
        <div class="rejilla">
            <div>
                <label for="departamento">Departamento</label>
                <select id="departamento" name="departamento" ${nuevo ? '' : 'disabled'}>
                    <option value="">— Seleccione —</option>
                    <c:forEach items="${departamentos}" var="d">
                        <option value="${d.codigo}" ${d.codigo == (empty cargo ? dep : cargo.departamento) ? 'selected' : ''}><c:out value="${d.descripcion}"/></option>
                    </c:forEach>
                </select>
            </div>
            <c:choose>
                <c:when test="${nuevo}">
                    <div>
                        <label>Código</label>
                        <input type="text" value="Automático" readonly>
                        <p class="ayuda">Se genera con el código del departamento y el siguiente número: por ejemplo PRO-003.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div>
                        <label>Código</label>
                        <input type="hidden" name="codigo" value="<c:out value='${cargo.codigo}'/>">
                        <input type="text" value="${cargo.codigoCompleto()}" readonly>
                        <p class="ayuda">El código no se puede modificar.</p>
                    </div>
                </c:otherwise>
            </c:choose>
            <div>
                <label for="descripcion">Descripción</label>
                <input type="text" id="descripcion" name="descripcion" maxlength="50" value="<c:out value='${cargo.descripcion}'/>">
            </div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar</button>
            <a class="btn sec" href="${ctx}/cargos?dep=${dep}">Cancelar</a>
        </p>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} cargo(s)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay cargos${empty q and empty dep ? '' : ' con ese filtro'}.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Departamento</th><th>Código</th><th>Descripción</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="c">
                        <tr>
                            <td><c:out value="${c.departamentoDescripcion}"/></td>
                            <td><strong>${c.codigoCompleto()}</strong></td>
                            <td><c:out value="${c.descripcion}"/></td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/cargos?dep=${c.departamento}&amp;editar=${c.codigo}">Editar</a>
                                <form method="post" action="${ctx}/cargos" data-confirmar="¿Eliminar el cargo ${c.codigoCompleto()}?">
                                    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="eliminar">
                                    <input type="hidden" name="departamento" value="${c.departamento}">
                                    <input type="hidden" name="codigo" value="${c.codigo}">
                                    <button class="btn chico peligro" type="submit">Eliminar</button>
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
