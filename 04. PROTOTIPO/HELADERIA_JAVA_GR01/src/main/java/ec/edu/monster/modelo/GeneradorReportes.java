package ec.edu.monster.modelo;

import java.io.IOException;
import java.io.InputStream;
import java.util.Collection;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperCompileManager;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.data.JRMapCollectionDataSource;

/** Llena las plantillas .jrxml con JasperReports y devuelve el PDF (ECUD-15). */
public final class GeneradorReportes {

    /** La compilación de un .jrxml es lenta: se hace una vez por tipo y se conserva en memoria. */
    private static final Map<TipoReporte, JasperReport> COMPILADOS = new ConcurrentHashMap<>();

    /** Mismo formato numérico de las pantallas: 1.234,50 */
    private static final Locale LOCALE = Locale.forLanguageTag("es-EC");

    private GeneradorReportes() {
    }

    public static byte[] generarPdf(TipoReporte tipo, Collection<Map<String, ?>> datos, Map<String, Object> parametros)
            throws JRException, IOException {
        JasperReport plantilla = compilado(tipo);
        parametros.put(JRParameter.REPORT_LOCALE, LOCALE);
        JasperPrint impreso = JasperFillManager.fillReport(plantilla, parametros, new JRMapCollectionDataSource(datos));
        return JasperExportManager.exportReportToPdf(impreso);
    }

    private static JasperReport compilado(TipoReporte tipo) throws JRException, IOException {
        JasperReport r = COMPILADOS.get(tipo);
        if (r == null) {
            try (InputStream in = GeneradorReportes.class.getResourceAsStream(tipo.plantilla())) {
                if (in == null) {
                    throw new IOException("No se encontró la plantilla " + tipo.plantilla());
                }
                r = JasperCompileManager.compileReport(in);
            }
            COMPILADOS.put(tipo, r);
        }
        return r;
    }
}
