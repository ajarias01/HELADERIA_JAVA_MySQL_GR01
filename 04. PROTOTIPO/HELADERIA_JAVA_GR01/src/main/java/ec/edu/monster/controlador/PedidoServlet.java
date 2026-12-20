package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoClientes;
import ec.edu.monster.modelo.CatalogoHeladeria;
import ec.edu.monster.modelo.CatalogoPedidos;
import ec.edu.monster.modelo.Configuracion;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.ResumenPedido;
import ec.edu.monster.modelo.SesionAcceso;
import ec.edu.monster.modelo.Validaciones;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;

@WebServlet("/pedidos")
public class PedidoServlet extends HttpServlet {

    private final CatalogoHeladeria carta = new CatalogoHeladeria();
    private final CatalogoPedidos pedidos = new CatalogoPedidos();
    private final CatalogoClientes clientes = new CatalogoClientes();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SesionAcceso s = Vista.sesion(req);
        try {
            if (req.getParameter("nuevo") != null) {
                if (!s.puede("2P1")) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                    return;
                }
                formulario(req, resp, Vista.param(req, "cliente"), List.of());
            } else if (req.getParameter("ver") != null) {
                resumen(req, resp, s);
            } else {
                if (!s.puede("2P2")) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                    return;
                }
                consulta(req, resp, s);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        SesionAcceso s = Vista.sesion(req);
        try {
            if ("anular".equals(req.getParameter("accion"))) {
                // RF-PED-005: solo el administrador anula
                if (!s.administrador() || !s.puede("2P2")) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Solo el administrador puede anular pedidos.");
                    return;
                }
                int codigo = entero(Vista.param(req, "codigo"));
                Vista.avisar(req, pedidos.anular(codigo)
                        ? "Pedido N.º " + codigo + " anulado."
                        : "El pedido no existe o ya estaba anulado.");
                String filtros = Vista.param(req, "filtros");
                Vista.redirigir(req, resp, "pedidos" + (filtros.matches("[\\w=&%.\\-]*") && !filtros.isEmpty() ? "?" + filtros : ""));
                return;
            }
            if (!s.puede("2P1")) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            registrar(req, resp, s);
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    // ------------------------------------------------------------------ registrar

    private void registrar(HttpServletRequest req, HttpServletResponse resp, SesionAcceso s)
            throws ServletException, IOException, SQLException {
        String cliente = Vista.param(req, "cliente");
        String sabor = Vista.param(req, "sabor");
        String cono = Vista.param(req, "cono");
        String[] marcados = req.getParameterValues("complementos");
        List<String> comps = marcados == null ? List.of() : Arrays.asList(marcados);

        List<String> errores = new ArrayList<>();
        if (!cliente.matches("CLI-\\d{6}")) {
            errores.add("Seleccione primero al cliente.");
        }
        // RN-005: exactamente un sabor y un cono
        if (!Validaciones.codigoCarta(sabor)) {
            errores.add("Seleccione un sabor de helado.");
        }
        if (!Validaciones.codigoCarta(cono)) {
            errores.add("Seleccione un tipo de cono.");
        }
        if (comps.stream().anyMatch(c -> !Validaciones.codigoCarta(c))) {
            errores.add("La lista de complementos no es válida.");
        }
        if (errores.isEmpty()) {
            try {
                int numero = pedidos.registrar(cliente, sabor, cono, comps, s.login());
                Vista.avisar(req, "Pedido N.º " + numero + " registrado correctamente.");
                Vista.redirigir(req, resp, "pedidos?ver=" + numero);
                return;
            } catch (ReglaNegocioException e) {
                errores.add(e.getMessage());
            }
        }
        req.setAttribute("selSabor", sabor);
        req.setAttribute("selCono", cono);
        req.setAttribute("selComp", new HashSet<>(comps));
        formulario(req, resp, cliente, errores);
    }

    private void formulario(HttpServletRequest req, HttpServletResponse resp, String codigoCliente, List<String> errores)
            throws ServletException, IOException, SQLException {
        List<String> lista = new ArrayList<>(errores);
        req.setAttribute("codigoCliente", codigoCliente);
        if (req.getAttribute("selComp") == null) {
            req.setAttribute("selComp", java.util.Set.of());
        }
        if (!codigoCliente.isEmpty()) {
            if (!codigoCliente.matches("CLI-\\d{6}")) {
                lista.add("El cliente seleccionado no es válido.");
            } else {
                clientes.buscar(codigoCliente).ifPresentOrElse(
                        c -> req.setAttribute(c.activo() ? "cliente" : "clienteInactivo", c),
                        () -> req.setAttribute("clienteNoExiste", true));
            }
        }
        req.setAttribute("clientes", clientes.activos());
        req.setAttribute("sabores", carta.sabores());
        req.setAttribute("conos", carta.tiposCono());
        req.setAttribute("complementos", carta.complementos());
        req.setAttribute("tarifaIva", Configuracion.iva());
        req.setAttribute("errores", lista);
        Vista.mostrar(req, resp, "frmpedido");
    }

    // ------------------------------------------------------------------ resumen y consulta

    private void resumen(HttpServletRequest req, HttpServletResponse resp, SesionAcceso s)
            throws ServletException, IOException, SQLException {
        Optional<ResumenPedido> r = pedidos.obtener(entero(Vista.param(req, "ver")));
        // El vendedor solo ve sus pedidos; el administrador ve todos
        if (r.isEmpty() || (!s.administrador() && !r.get().pedido().usuario().equals(s.login()))) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "El pedido no existe.");
            return;
        }
        req.setAttribute("r", r.get());
        req.setAttribute("tarifaIva", Configuracion.iva());
        Vista.mostrar(req, resp, "resumen");
    }

    private void consulta(HttpServletRequest req, HttpServletResponse resp, SesionAcceso s)
            throws ServletException, IOException, SQLException {
        LocalDate hoy = LocalDate.now();
        LocalDate desde = fecha(Vista.param(req, "desde"), hoy);
        LocalDate hasta = fecha(Vista.param(req, "hasta"), hoy);
        if (hasta.isBefore(desde)) {
            LocalDate t = desde;
            desde = hasta;
            hasta = t;
        }
        String cliente = Vista.param(req, "cliente");
        String estado = Vista.param(req, "estado");
        if (!estado.matches("[AI]?")) {
            estado = "";
        }
        var lista = pedidos.buscar(desde, hasta, cliente, estado,
                s.administrador() ? null : s.login());
        req.setAttribute("desde", desde);
        req.setAttribute("hasta", hasta);
        req.setAttribute("cliente", cliente);
        req.setAttribute("estado", estado);
        req.setAttribute("lista", lista);
        req.setAttribute("filtros", req.getQueryString() == null ? "" : req.getQueryString());
        req.setAttribute("totalActivos", lista.stream().filter(p -> p.activo())
                .map(p -> p.total()).reduce(java.math.BigDecimal.ZERO, java.math.BigDecimal::add));
        Vista.mostrar(req, resp, "frmpedidos");
    }

    private static LocalDate fecha(String texto, LocalDate porDefecto) {
        try {
            return texto.isEmpty() ? porDefecto : LocalDate.parse(texto);
        } catch (DateTimeParseException e) {
            return porDefecto;
        }
    }

    private static int entero(String texto) {
        try {
            return Integer.parseInt(texto);
        } catch (NumberFormatException e) {
            return -1;
        }
    }
}
