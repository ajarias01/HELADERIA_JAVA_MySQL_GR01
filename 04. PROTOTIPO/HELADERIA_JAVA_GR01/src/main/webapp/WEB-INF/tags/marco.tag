<%@ tag pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ attribute name="titulo" required="true" %>
<%@ attribute name="menu" required="false" %>
<!doctype html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#c2335f">
    <title>${titulo} | SGHM</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/acceso.css">
    <script src="${pageContext.request.contextPath}/js/acceso.js" defer></script>
</head>
<body>
    <c:if test="${menu eq 'true'}"><jsp:include page="/WEB-INF/vistas/plantilla/menu.jsp" /></c:if>
    <main class="portal">
        <aside class="campus" aria-label="Edición inspirada en Monsters University">
            <img class="mascota" src="${pageContext.request.contextPath}/img/sullivan.jpg" alt="Sullivan con uniforme de heladero: gorro, mandil y cuchara para helado" width="960" height="1408">
        </aside>
        <section class="panel" aria-labelledby="titulo">
            <div class="panel-contenido">
                <div class="marca">
                    <span class="escudo" aria-hidden="true">M</span>
                    <div><strong>SGHM</strong><span>Heladería Master Monster</span></div>
                </div>
                <jsp:doBody />
            </div>
        </section>
    </main>
</body>
</html>
