package ec.edu.monster.controlador;

import jakarta.el.ELContext;
import jakarta.el.ELResolver;
import jakarta.el.PropertyNotWritableException;
import java.lang.reflect.RecordComponent;

public class RecordELResolver extends ELResolver {

    private static RecordComponent componente(Object base, Object propiedad) {
        if (base == null || propiedad == null || !base.getClass().isRecord()) {
            return null;
        }
        for (RecordComponent rc : base.getClass().getRecordComponents()) {
            if (rc.getName().equals(propiedad.toString())) {
                return rc;
            }
        }
        return null;
    }

    @Override
    public Object getValue(ELContext ctx, Object base, Object propiedad) {
        RecordComponent rc = componente(base, propiedad);
        if (rc == null) {
            return null;
        }
        try {
            Object valor = rc.getAccessor().invoke(base);
            ctx.setPropertyResolved(base, propiedad);
            return valor;
        } catch (ReflectiveOperationException e) {
            throw new jakarta.el.ELException(e);
        }
    }

    @Override
    public Class<?> getType(ELContext ctx, Object base, Object propiedad) {
        RecordComponent rc = componente(base, propiedad);
        if (rc != null) {
            ctx.setPropertyResolved(base, propiedad);
        }
        return null; // solo lectura
    }

    @Override
    public void setValue(ELContext ctx, Object base, Object propiedad, Object valor) {
        if (componente(base, propiedad) != null) {
            throw new PropertyNotWritableException("Los records son de solo lectura");
        }
    }

    @Override
    public boolean isReadOnly(ELContext ctx, Object base, Object propiedad) {
        if (componente(base, propiedad) != null) {
            ctx.setPropertyResolved(base, propiedad);
            return true;
        }
        return false;
    }

    @Override
    public Class<?> getCommonPropertyType(ELContext ctx, Object base) {
        return base != null && base.getClass().isRecord() ? String.class : null;
    }

    /** Existía en EL 5, desaparece en EL 6: sin @Override para compilar en ambas. */
    public java.util.Iterator<java.beans.FeatureDescriptor> getFeatureDescriptors(ELContext ctx, Object base) {
        return null;
    }
}

