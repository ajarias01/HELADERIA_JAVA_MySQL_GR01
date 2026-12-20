<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Departamentos"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Departamentos</h1>

<div class="tarjeta no-imprimir">
    <div class="fila">
        <form method="get" action="${ctx}/departamentos" style="flex:1 1 320px; display:flex; gap:.6rem; align-items:flex-end">
            <div style="flex:1"><label for="q">Buscar por código o descripción</label>
                <input type="text" id="q" name="q" maxlength="50" value="<c:out value='${q}'/>"></div>
            <button class="btn sec" type="submit">Buscar</button>
        </form>
        <a class="btn menta" href="${ctx}/departamentos?nuevo">+ Nuevo</a>
    </div>
</div>

<c:if test="${nuevo or not empty departamento}">
    <form class="tarjeta" method="post" action="${ctx}/departamentos">
        <h2>${nuevo ? 'Nuevo departamento' : 'Editar departamento'}</h2>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="guardar">
        <input type="hidden" name="esNuevo" value="${nuevo ? 'true' : 'false'}">
        <input type="hidden" name="codigo" value="<c:out value='${departamento.codigo}'/>">
        <div class="rejilla">
            <c:if test="${not nuevo}">
                <div>
                    <label>Código</label>
                    <input type="text" value="<c:out value='${departamento.codigo}'/>" readonly>
                    <p class="ayuda">El código no se puede modificar.</p>
                </div>
            </c:if>
            <div>
                <label for="descripcion">Descripción</label>
                <input type="text" id="descripcion" name="descripcion" maxlength="50" value="<c:out value='${departamento.descripcion}'/>">
                <c:if test="${nuevo}"><p class="ayuda">El código de 3 letras se genera automáticamente a partir del nombre.</p></c:if>
            </div>
        </div>
        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar</button>
            <a class="btn sec" href="${ctx}/departamentos">Cancelar</a>
        </p>
    </form>
</c:if>

<div class="tarjeta">
    <h2>${lista.size()} departamento(s)</h2>
    <c:choose>
        <c:when test="${empty lista}"><p class="ayuda">No hay departamentos${empty q ? '' : ' con ese filtro'}.</p></c:when>
        <c:otherwise>
            <div class="tabla-scroll">
                <table class="datos">
                    <thead><tr><th>Código</th><th>Descripción</th><th>Cargos</th><th></th></tr></thead>
                    <tbody>
                    <c:forEach items="${lista}" var="d">
                        <tr>
                            <td><strong>${d.codigo}</strong></td>
                            <td><c:out value="${d.descripcion}"/></td>
                            <td class="num">${d.cargos}</td>
                            <td style="display:flex; gap:.4rem">
                                <a class="btn chico sec" href="${ctx}/departamentos?editar=${d.codigo}">Editar</a>
                                <c:if test="${s.puede('1B2')}"><a class="btn chico sec" href="${ctx}/cargos?dep=${d.codigo}">Cargos</a></c:if>
                                <c:if test="${d.cargos == 0}">
                                    <form method="post" action="${ctx}/departamentos" data-confirmar="¿Eliminar el departamento ${d.codigo}?">
                                        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
                                        <input type="hidden" name="accion" value="eliminar">
                                        <input type="hidden" name="codigo" value="${d.codigo}">
                                        <button class="btn chico peligro" type="submit">Eliminar</button>
                                    </form>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <p class="ayuda">Un departamento con cargos asociados no se puede eliminar.</p>
        </c:otherwise>
    </c:choose>
</div>
<%@ include file="plantilla/pie.jspf" %>
