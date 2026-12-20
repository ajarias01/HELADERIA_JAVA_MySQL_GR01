package ec.edu.monster.controlador;

import ec.edu.monster.modelo.CatalogoPersona;
import ec.edu.monster.modelo.Configuracion;
import ec.edu.monster.modelo.Opcion;
import ec.edu.monster.modelo.Persona;
import ec.edu.monster.modelo.ReglaNegocioException;
import ec.edu.monster.modelo.TipoDocumento;
import ec.edu.monster.modelo.Validaciones;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

/**
 * CU-08 Gestionar personas (ECUD-08.1). Opción 1B3.
 * GET /persona?q | ?nuevo | ?editar=PER-000001     POST accion=guardar (multipart) | estado
 */
@WebServlet("/persona")
@MultipartConfig(maxFileSize = 10 * 1024 * 1024, maxRequestSize = 12 * 1024 * 1024)
public class PersonaServlet extends HttpServlet {

    private final CatalogoPersona personas = new CatalogoPersona();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String editar = Vista.param(req, "editar");
            if (!editar.isEmpty()) {
                Optional<Persona> p = editar.matches("PER-\\d{6}") ? personas.buscar(editar) : Optional.empty();
                if (p.isPresent()) {
                    req.setAttribute("persona", p.get());
                } else {
                    req.setAttribute("errores", List.of("La persona «" + editar + "» no existe."));
                }
            } else if (req.getParameter("nuevo") != null) {
                req.setAttribute("nuevo", true);
            }
            mostrar(req, resp, Vista.param(req, "q"));
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            if ("estado".equals(req.getParameter("accion"))) {
                cambiarEstado(req, resp);
            } else {
                guardar(req, resp);
            }
        } catch (SQLException e) {
            throw Vista.errorBD(e);
        }
    }

    // ---------------------------------------------------------------- guardar

    private void guardar(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        boolean nuevo = "true".equals(req.getParameter("esNuevo"));
        String codigo = Vista.param(req, "codigo");
        String nombres = Validaciones.limpiar(req.getParameter("nombres"));
        String apellidos = Validaciones.limpiar(req.getParameter("apellidos"));
        String tipoDoc = Vista.param(req, "tipoDocumento");
        String numeroDoc = Vista.param(req, "numeroDocumento").toUpperCase();
        String email = Vista.param(req, "email").toLowerCase();
        String genero = Vista.param(req, "genero");
        String estadoCivil = Vista.param(req, "estadoCivil");
        boolean discapacidad = "S".equals(req.getParameter("discapacidad"));

        List<String> errores = new ArrayList<>();
        if (!Validaciones.nombre(nombres) || nombres.length() > 50) {
            errores.add("Los nombres son obligatorios: solo letras y espacios, de 2 a 50 caracteres.");
        }
        if (!Validaciones.nombre(apellidos) || apellidos.length() > 50) {
            errores.add("Los apellidos son obligatorios: solo letras y espacios, de 2 a 50 caracteres.");
        }
        // Cédula, pasaporte o sin documento: un listbox y un solo campo de número
        TipoDocumento td = TipoDocumento.de(tipoDoc);
        String cedula = "";
        String pasaporte = "";
        if (td == null) {
            errores.add("Seleccione el tipo de documento.");
        } else if (td != TipoDocumento.NINGUNO) {
            String problema = td.validar(numeroDoc);
            if (problema != null) {
                errores.add(problema);
            } else if (td == TipoDocumento.CEDULA) {
                cedula = numeroDoc;
            } else {
                pasaporte = numeroDoc;
            }
        }
        if (!email.isEmpty() && (email.length() > 50 || !Validaciones.email(email))) {
            errores.add("El correo electrónico no es válido (máximo 50 caracteres).");
        }
        LocalDate nacimiento = null;
        try {
            nacimiento = LocalDate.parse(Vista.param(req, "fechaNacimiento"));
            if (nacimiento.isAfter(LocalDate.now()) || nacimiento.getYear() < 1900) {
                errores.add("La fecha de nacimiento no es válida.");
            }
        } catch (DateTimeParseException e) {
            errores.add("La fecha de nacimiento es obligatoria.");
        }
        int cargas = -1;
        try {
            cargas = Integer.parseInt(Vista.param(req, "cargas"));
        } catch (NumberFormatException e) {
            // se informa abajo
        }
        if (cargas < 0 || cargas > 99) {
            errores.add("Las cargas familiares deben ser un número entre 0 y 99.");
        }
        List<Opcion> generos = personas.generos();
        List<Opcion> civiles = personas.estadosCiviles();
        if (generos.stream().noneMatch(g -> g.codigo().equals(genero))) {
            errores.add("Seleccione el género.");
        }
        if (civiles.stream().noneMatch(c -> c.codigo().equals(estadoCivil))) {
            errores.add("Seleccione el estado civil.");
        }

        Part foto = req.getPart("foto");
        boolean traeFoto = foto != null && foto.getSize() > 0;
        if (traeFoto) {
            String problema = Imagenes.validar(foto, "La fotografía");
            if (problema != null) {
                errores.add(problema);
            }
        }

        Optional<Persona> existente = Optional.empty();
        if (!nuevo) {
            existente = codigo.matches("PER-\\d{6}") ? personas.buscar(codigo) : Optional.empty();
            if (existente.isEmpty()) {
                errores.add("La persona ya no existe.");
            }
        }
        String fotoActual = existente.map(Persona::foto).orElse("default.png");
        String estado = existente.map(Persona::estado).orElse("A");
        boolean conUsuario = existente.map(Persona::conUsuario).orElse(false);

        if (errores.isEmpty()) {
            Path archivo = null;
            String nombreFoto = fotoActual;
            if (traeFoto) {
                nombreFoto = Imagenes.guardar(foto, Configuracion.carpetaFotos(),
                        nuevo ? "PER" : codigo);
                archivo = Configuracion.carpetaFotos().resolve(nombreFoto);
            }
            Persona p = new Persona(codigo, genero, "", estadoCivil, "", apellidos, nombres, nacimiento,
                    cedula, pasaporte, email, cargas, nombreFoto, discapacidad, estado, conUsuario);
            try {
                if (nuevo) {
                    String nuevoCodigo = personas.crear(p);
                    Vista.avisar(req, "Persona registrada con el código " + nuevoCodigo + ".");
                } else {
                    personas.actualizar(p);
                    if (traeFoto && !fotoActual.equals("default.png")) {
                        Files.deleteIfExists(Configuracion.carpetaFotos().resolve(fotoActual));
                    }
                    Vista.avisar(req, "Registro guardado correctamente.");
                }
                Vista.redirigir(req, resp, "persona");
                return;
            } catch (ReglaNegocioException e) {
                errores.add(e.getMessage());
                if (archivo != null) {
                    Files.deleteIfExists(archivo);
                }
            } catch (SQLException e) {
                if (archivo != null) {
                    Files.deleteIfExists(archivo);
                }
                throw e;
            }
        }
        req.setAttribute("errores", errores);
        req.setAttribute("nuevo", nuevo);
        req.setAttribute("persona", new Persona(codigo, genero, "", estadoCivil, "", apellidos, nombres, nacimiento,
                cedula, pasaporte, email, Math.max(cargas, 0), fotoActual, discapacidad, estado, conUsuario));
        mostrar(req, resp, "");
    }

    private void cambiarEstado(HttpServletRequest req, HttpServletResponse resp) throws IOException, SQLException {
        String codigo = Vista.param(req, "codigo");
        String estado = Vista.param(req, "estado");
        if (!codigo.matches("PER-\\d{6}") || !(estado.equals("A") || estado.equals("I"))) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        try {
            personas.cambiarEstado(codigo, estado);
            Vista.avisar(req, estado.equals("I") ? "Persona " + codigo + " inactivada." : "Persona " + codigo + " reactivada.");
        } catch (ReglaNegocioException e) {
            Vista.avisar(req, e.getMessage());
        }
        Vista.redirigir(req, resp, "persona");
    }

    private void mostrar(HttpServletRequest req, HttpServletResponse resp, String q)
            throws ServletException, IOException, SQLException {
        req.setAttribute("q", q);
        req.setAttribute("lista", personas.listar(q));
        req.setAttribute("generos", personas.generos());
        req.setAttribute("civiles", personas.estadosCiviles());
        req.setAttribute("tiposDocumento", TipoDocumento.opciones());
        Vista.mostrar(req, resp, "frmperso");
    }
}
