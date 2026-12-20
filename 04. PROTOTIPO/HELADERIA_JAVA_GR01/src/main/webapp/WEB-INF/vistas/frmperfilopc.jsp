<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Asignar opción a perfil"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Asignar opciones a un perfil</h1>

<form class="tarjeta no-imprimir" method="get" action="${ctx}/perfiles">
    <input type="hidden" name="opciones" value="">
    <div class="fila">
        <div>
            <label for="perfil">Perfil</label>
            <select id="perfil" name="perfil">
                <option value="">— Seleccione —</option>
                <c:forEach items="${perfilesTodos}" var="p">
                    <option value="${p.codigo}" ${p.codigo == perfilSel.codigo ? 'selected' : ''}>${p.codigo} · <c:out value="${p.descripcion}"/></option>
                </c:forEach>
            </select>
        </div>
        <button class="btn sec" type="submit">Ver opciones</button>
    </div>
</form>

<c:if test="${not empty perfilSel}">
    <form class="tarjeta" id="frmArbol" method="post" action="${ctx}/perfiles">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="accion" value="opciones">
        <input type="hidden" name="perfil" value="${perfilSel.codigo}">

        <div class="arbol-barra no-imprimir">
            <button class="btn chico sec" type="button" data-arbol="expandir">+ Expandir todo</button>
            <button class="btn chico sec" type="button" data-arbol="contraer">− Contraer todo</button>
            <button class="btn chico sec" type="button" data-arbol="marcar">☑ Marcar todo</button>
            <button class="btn chico sec" type="button" data-arbol="desmarcar">☐ Desmarcar todo</button>
            <span class="cuenta-total" data-total></span>
        </div>
        <c:if test="${not empty obligatorias}">
            <p class="ayuda">Las opciones de administración de seguridad no se pueden quitar al perfil ADMIN001.</p>
        </c:if>

        <ul class="arbol" role="tree">
            <li>
                <details class="raiz" open>
                    <summary><input type="checkbox" data-nodo aria-label="Todas las opciones">
                        <span>Opciones del perfil ${perfilSel.codigo} · <c:out value="${perfilSel.descripcion}"/>
                        <span class="cuenta" data-cuenta></span></span></summary>
                    <ul role="group">
                        <c:forEach items="${grupos}" var="g">
                            <li>
                                <details open>
                                    <summary><input type="checkbox" data-nodo aria-label="Todas las opciones de <c:out value='${g.key}'/>">
                                        <span style="font-weight:600"><c:out value="${g.key}"/> <span class="cuenta" data-cuenta></span></span></summary>
                                    <ul role="group">
                                        <c:forEach items="${g.value}" var="cat">
                                            <li>
                                                <details open>
                                                    <summary><input type="checkbox" data-nodo aria-label="Todas las opciones de <c:out value='${cat.key}'/>">
                                                        <span><c:out value="${cat.key}"/> <span class="cuenta" data-cuenta></span></span></summary>
                                                    <ul role="group">
                                                        <c:forEach items="${cat.value}" var="o">
                                                            <li class="hoja" role="treeitem">
                                                                <label>
                                                                    <input type="checkbox" name="opcion" value="${o.codigo}"
                                                                           ${(vigentes.contains(o.codigo) or obligatorias.contains(o.codigo)) ? 'checked' : ''}${obligatorias.contains(o.codigo) ? ' disabled' : ''}>
                                                                    <span><strong>${o.codigo}</strong> · <c:out value="${o.descripcion}"/>
                                                                        <c:if test="${not o.disponible}"><small class="ayuda">(en construcción)</small></c:if></span>
                                                                </label>
                                                            </li>
                                                        </c:forEach>
                                                    </ul>
                                                </details>
                                            </li>
                                        </c:forEach>
                                    </ul>
                                </details>
                            </li>
                        </c:forEach>
                    </ul>
                </details>
            </li>
        </ul>

        <p style="margin-top:1.2rem; display:flex; gap:.6rem; flex-wrap:wrap">
            <button class="btn" type="submit">Guardar opciones</button>
            <a class="btn sec" href="${ctx}/perfiles?opciones">Cancelar</a>
        </p>
    </form>
    <script src="${ctx}/js/arbol.js" defer></script>
</c:if>
<%@ include file="plantilla/pie.jspf" %>
