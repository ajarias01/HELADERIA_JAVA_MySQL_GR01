<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="titulo" value="Cambiar clave"/>
<%@ include file="plantilla/cabecera.jspf" %>
<h1>Cambiar clave</h1>
<form class="tarjeta" method="post" action="${ctx}/clave" style="max-width:480px">
    <c:if test="${not empty sessionScope.claveTemporal}">
        <p class="ayuda">Su clave actual es temporal: debe reemplazarla antes de usar el sistema.</p>
    </c:if>
    <input type="hidden" name="csrf" value="${sessionScope.csrf}">
    <label for="actual">Clave actual</label>
    <input type="password" id="actual" name="actual" maxlength="64" required autocomplete="current-password">
    <label for="nueva">Nueva clave</label>
    <input type="password" id="nueva" name="nueva" minlength="8" maxlength="64" required autocomplete="new-password">
    <p class="ayuda">Entre 8 y 64 caracteres.</p>
    <label for="confirmacion">Confirmar nueva clave</label>
    <input type="password" id="confirmacion" name="confirmacion" minlength="8" maxlength="64" required autocomplete="new-password">
    <p style="margin-top:1.2rem"><button class="btn" type="submit">Guardar clave</button></p>
</form>
<%@ include file="plantilla/pie.jspf" %>
