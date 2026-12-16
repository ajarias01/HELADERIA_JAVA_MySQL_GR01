package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoHeladeria;
import ec.edu.monster.modelo.CatalogoPedidos;
import ec.edu.monster.modelo.GeneradorReportes;
import ec.edu.monster.modelo.Opcion;
import ec.edu.monster.modelo.SesionAcceso;
import ec.edu.monster.modelo.TipoReporte;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import net.sf.jasperreports.engine.JRException;

/**
 * CU-15 Generar reportes (ECUD-15.1).
 * GET /reporte?tipo=...            muestra el formulario (frmreportes.jsp)
 * GET /reporte?tipo&desde&hasta&generar   devuelve el PDF
 */
@WebServlet("/reporte")
public class ReporteServlet extends HttpServlet {

    private static final DateTimeFormatter FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter FECHA_HORA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private static final Map<String, String> AGRUPACIONES = Map.of(
            "sabor", "sabor de helado", "cono", "tipo de cono", "complemento", "complemento");

    private final CatalogoPedidos pedidos = new CatalogoPedidos();
    private final CatalogoHeladeria carta = new CatalogoHeladeria();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SesionAcceso s = Vista.sesion(req);
        List<TipoReporte> permitidos = new ArrayList<>();
        for (TipoReporte t : TipoReporte.values()) {
            if (s.puede(t.opcion())) {
                permitidos.add(t);
            }
        }
        if (permitidos.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene reportes habilitados.");
            return;
        }
        TipoReporte tipo = TipoReporte.porCodigo(Vista.param(req, "tipo"));
        if (tipo == null) {
            tipo = permitidos.get(0);
        } else if (!permitidos.contains(tipo)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Su perfil no tiene acceso a este reporte.");
            return;
        }

        LocalDate hoy = LocalDate.now();
        LocalDate desde = fecha(Vista.param(req, "desde"));
        LocalDate hasta = fecha(Vista.param(req, "hasta"));
        String agrupacion = AGRUPACIONES.containsKey(Vista.param(req, "agrupacion")) ? Vista.param(req, "agrupacion") : "sabor";

        if (req.getParameter("generar") != null) {
            List<String> errores = new ArrayList<>();
            if (tipo.usaFechas()) {
                if (desde == null || hasta == null) {
                    errores.add("Ingrese la fecha inicial y la fecha final.");
                } else if (desde.isAfter(hasta)) {
                    errores.add("La fecha inicial no puede ser posterior a la fecha final.");
                }
            }
            if (errores.isEmpty()) {
                generar(req, resp, s, tipo, desde, hasta, agrupacion);
                return;
            }
            req.setAttribute("errores", errores);
        }

        List<Opcion> tipos = new ArrayList<>();
        for (TipoReporte t : permitidos) {
            tipos.add(new Opcion(t.codigo(), t.descripcion()));
        }
        req.setAttribute("tipos", tipos);
        req.setAttribute("tipo", tipo.codigo());
        req.setAttribute("agrupaciones", List.of(new Opcion("sabor", "Sabor de helado"),
                new Opcion("cono", "Tipo de cono"), new Opcion("complemento", "Complemento")));
        req.setAttribute("agrupacion", agrupacion);
        req.setAttribute("desde", desde != null ? desde : hoy.withDayOfMonth(1));
        req.setAttribute("hasta", hasta != null ? hasta : hoy);
        Vista.mostrar(req, resp, "frmreportes");
    }

    private void generar(HttpServletRequest req, HttpServletResponse resp, SesionAcceso s, TipoReporte tipo,
            LocalDate desde, LocalDate hasta, String agrupacion) throws ServletException, IOException {
        Map<String, Object> parametros = new HashMap<>();
        parametros.put("generadoPor", s.nombre());
        parametros.put("generado", LocalDateTime.now().format(FECHA_HORA));
        if (tipo.usaFechas()) {
            parametros.put("rango", "Del " + desde.format(FECHA) + " al " + hasta.format(FECHA));
        }
        try {
            Collection<Map<String, ?>> datos;
            switch (tipo) {
                case PEDIDOS -> datos = pedidos.datosPedidos(desde, hasta);
                case VENTAS -> {
                    parametros.put("agrupacion", AGRUPACIONES.get(agrupacion));
                    datos = pedidos.datosVentas(agrupacion, desde, hasta);
                }
                default -> datos = carta.datosCarta();
            }
            byte[] pdf = GeneradorReportes.generarPdf(tipo, datos, parametros);

            String nombre = "reporte_" + tipo.codigo() + (tipo.usaFechas() ? "_" + desde + "_" + hasta : "") + ".pdf";
            resp.setContentType("application/pdf");
            resp.setHeader("Content-Disposition", "inline; filename=\"" + nombre + "\"");
            resp.setHeader("Cache-Control", "no-store");
            resp.setContentLength(pdf.length);
            resp.getOutputStream().write(pdf);
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        } catch (JRException e) {
            throw new ServletException("No se pudo generar el reporte.", e);
        }
    }

    private static LocalDate fecha(String texto) {
        try {
            return texto.isEmpty() ? null : LocalDate.parse(texto);
        } catch (DateTimeParseException e) {
            return null;
        }
    }
}
