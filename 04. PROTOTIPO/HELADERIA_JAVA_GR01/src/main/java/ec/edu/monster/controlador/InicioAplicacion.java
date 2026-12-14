package ec.edu.monster.controlador;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.jsp.JspFactory;

/** Registra el resolver de records al desplegar la aplicación. */
@WebListener
public class InicioAplicacion implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent e) {
        JspFactory.getDefaultFactory()
                .getJspApplicationContext(e.getServletContext())
                .addELResolver(new RecordELResolver());
    }
}

