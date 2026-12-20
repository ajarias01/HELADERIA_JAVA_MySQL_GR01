package ec.edu.monster.modelo;

import java.security.SecureRandom;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.function.Predicate;

/** Genera el login y la clave temporal de los usuarios, y los códigos de departamentos. */
public final class GeneradorCredenciales {

    private static final SecureRandom AZAR = new SecureRandom();
    // sin caracteres ambiguos (0/O, 1/l/I) para poder dictar la clave sin equivocaciones
    private static final String MAYUSCULAS = "ABCDEFGHJKLMNPQRSTUVWXYZ";
    private static final String MINUSCULAS = "abcdefghijkmnopqrstuvwxyz";
    private static final String DIGITOS = "23456789";

    private GeneradorCredenciales() {
    }

    /** Minúsculas sin tildes ni símbolos: «Benítez» -> «benitez». */
    static String simplificar(String texto) {
        String t = Normalizer.normalize(texto == null ? "" : texto, Normalizer.Form.NFD).replaceAll("\\p{M}", "");
        return t.toLowerCase().replaceAll("[^a-z0-9]", "");
    }

    /**
     * Inicial del primer nombre + primer apellido: «Camila Andrea» «Benítez Ortega» -> cbenitez.
     * Si ya existe se le agrega 2, 3, 4... (cbenitez2).
     */
    public static String login(String nombres, String apellidos, Predicate<String> ocupado) {
        String nombre = primeraPalabra(nombres);
        String apellido = primeraPalabra(apellidos);
        String base = simplificar(nombre).isEmpty() ? "" : simplificar(nombre).substring(0, 1);
        base += simplificar(apellido);
        if (base.length() < 3) {
            base = (base + "usr").substring(0, Math.max(3, base.length()));
        }
        base = base.substring(0, Math.min(base.length(), 20));
        String candidato = base;
        for (int n = 2; ocupado.test(candidato); n++) {
            candidato = base + n;
        }
        return candidato;
    }

    private static String primeraPalabra(String texto) {
        String[] p = texto == null ? new String[0] : texto.trim().split("\\s+");
        return p.length == 0 ? "" : p[0];
    }

    /** Clave temporal de 12 caracteres con mayúsculas, minúsculas y números (cumple RN-023). */
    public static String clave() {
        String todos = MAYUSCULAS + MINUSCULAS + DIGITOS;
        List<Character> c = new ArrayList<>();
        c.add(MAYUSCULAS.charAt(AZAR.nextInt(MAYUSCULAS.length())));
        c.add(MINUSCULAS.charAt(AZAR.nextInt(MINUSCULAS.length())));
        c.add(DIGITOS.charAt(AZAR.nextInt(DIGITOS.length())));
        while (c.size() < 12) {
            c.add(todos.charAt(AZAR.nextInt(todos.length())));
        }
        Collections.shuffle(c, AZAR);
        StringBuilder sb = new StringBuilder();
        c.forEach(sb::append);
        return sb.toString();
    }

    /**
     * Código de departamento (3 letras) a partir de su nombre: «Producción» -> PRO. Si ya existe prueba
     * con otras combinaciones de sus letras (PRD, PRC...) y, como último recurso, recorre el alfabeto.
     */
    public static String codigoDepartamento(String descripcion, Predicate<String> ocupado) {
        List<String> palabras = new ArrayList<>();
        for (String p : (descripcion == null ? "" : descripcion).split("\\s+")) {
            String s = simplificar(p).replaceAll("[0-9]", "").toUpperCase();
            if (s.length() > 2 || (!s.isEmpty() && palabras.isEmpty())) {   // se omiten «de», «la», «y»...
                palabras.add(s);
            }
        }
        String letras = String.join("", palabras);
        while (letras.length() < 3) {
            letras += "X";
        }
        List<String> candidatos = new ArrayList<>();
        candidatos.add(letras.substring(0, 3));
        if (palabras.size() >= 3) {
            candidatos.add("" + palabras.get(0).charAt(0) + palabras.get(1).charAt(0) + palabras.get(2).charAt(0));
        }
        if (palabras.size() >= 2) {
            candidatos.add(palabras.get(0).substring(0, Math.min(2, palabras.get(0).length())) + palabras.get(1).charAt(0));
        }
        for (int i = 1; i < letras.length(); i++) {
            for (int j = i + 1; j < letras.length(); j++) {
                candidatos.add("" + letras.charAt(0) + letras.charAt(i) + letras.charAt(j));
            }
        }
        for (String c : candidatos) {
            if (!ocupado.test(c)) {
                return c;
            }
        }
        for (char a = 'A'; a <= 'Z'; a++) {
            for (char b = 'A'; b <= 'Z'; b++) {
                String c = "" + letras.charAt(0) + a + b;
                if (!ocupado.test(c)) {
                    return c;
                }
            }
        }
        throw new IllegalStateException("No hay códigos de departamento disponibles");
    }
}
