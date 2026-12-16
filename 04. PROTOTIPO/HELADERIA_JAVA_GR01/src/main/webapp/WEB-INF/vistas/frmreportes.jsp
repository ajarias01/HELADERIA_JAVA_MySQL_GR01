<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Reportes"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Reportes</h1>

<form class="tarjeta" id="frmReporte" method="get" action="${ctx}/reporte" style="max-width:640px">
    <input type="hidden" name="generar" value="1">
    <label for="tipo">Tipo de reporte</label>
    <select id="tipo" name="tipo">
        <c:forEach items="${tipos}" var="t">
            <option value="${t.codigo}" ${t.codigo == tipo ? 'selected' : ''}><c:out value="${t.descripcion}"/></option>
        </c:forEach>
    </select>

    <div id="bloqueFechas" class="fila">
        <div><label for="desde">Fecha inicial</label><input type="date" id="desde" name="desde" value="${desde}"></div>
        <div><label for="hasta">Fecha final</label><input type="date" id="hasta" name="hasta" value="${hasta}"></div>
    </div>

    <div id="bloqueAgrupacion">
        <label for="agrupacion">Agrupar ventas por</label>
        <select id="agrupacion" name="agrupacion">
            <c:forEach items="${agrupaciones}" var="a">
                <option value="${a.codigo}" ${a.codigo == agrupacion ? 'selected' : ''}><c:out value="${a.descripcion}"/></option>
            </c:forEach>
        </select>
    </div>

    <p id="notaTipo" class="ayuda"></p>
    <p style="margin-top:1.2rem"><button class="btn" type="submit">Generar PDF</button></p>
</form>

<script>
    (function () {
        const tipo = document.getElementById('tipo');
        const notas = {
            pedidos: 'Lista los pedidos activos del rango, con subtotal, IVA y total.',
            ventas: 'Cantidades y montos vendidos de cada producto en el rango (pedidos activos).',
            carta: 'Lista los productos activos de la carta con su precio. No necesita fechas.'
        };
        function actualizar() {
            document.getElementById('bloqueFechas').style.display = tipo.value === 'carta' ? 'none' : '';
            document.getElementById('bloqueAgrupacion').style.display = tipo.value === 'ventas' ? '' : 'none';
            document.getElementById('notaTipo').textContent = notas[tipo.value] || '';
        }
        tipo.addEventListener('change', actualizar);
        actualizar();
        document.getElementById('frmReporte').addEventListener('submit', function (ev) {
            if (tipo.value === 'carta') return;
            const d = document.getElementById('desde').value, h = document.getElementById('hasta').value;
            if (!d || !h || d > h) {
                ev.preventDefault();
                alert(!d || !h ? 'Ingrese la fecha inicial y la fecha final.' : 'La fecha inicial no puede ser posterior a la fecha final.');
            }
        });
    })();
</script>
<%@ include file="plantilla/pie.jspf" %>
