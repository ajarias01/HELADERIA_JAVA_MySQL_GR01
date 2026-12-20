/* Validaciones del lado del navegador (el servidor vuelve a validar todo). */

/** RN-001: cédula ecuatoriana con módulo 10. */
function cedulaValida(cedula) {
    if (!/^\d{10}$/.test(cedula)) return false;
    const provincia = parseInt(cedula.substring(0, 2), 10);
    if (provincia < 1 || provincia > 24) return false;
    let suma = 0;
    for (let i = 0; i < 9; i++) {
        let d = parseInt(cedula[i], 10) * (i % 2 === 0 ? 2 : 1);
        suma += d > 9 ? d - 9 : d;
    }
    return (10 - (suma % 10)) % 10 === parseInt(cedula[9], 10);
}

/** Valida el número según el tipo de documento: C cédula, P pasaporte, N sin documento. Devuelve el error o null. */
function validarDocumento(tipo, numero) {
    if (tipo === 'C') return cedulaValida(numero) ? null : 'La cédula no es válida (10 dígitos, provincia 01-24 y dígito verificador).';
    if (tipo === 'P') return /^[A-Za-z0-9]{5,15}$/.test(numero) ? null : 'El pasaporte debe tener de 5 a 15 letras o números.';
    return null;
}

/** Muestra u oculta el campo de número según el tipo de documento elegido en el listbox. */
function enlazarDocumento(form) {
    var tipo = form.querySelector('[name=tipoDocumento]'), bloque = form.querySelector('#bloqueNumero');
    var num = form.querySelector('[name=numeroDocumento]'), ayuda = form.querySelector('#ayudaNumero');
    if (!tipo || !bloque) return;
    function actualizar() {
        bloque.style.display = tipo.value === 'N' ? 'none' : '';
        if (tipo.value === 'N') num.value = '';
        ayuda.textContent = tipo.value === 'C' ? '10 dígitos.' : (tipo.value === 'P' ? '5 a 15 letras o números.' : '');
        num.maxLength = tipo.value === 'C' ? 10 : 15;
        num.inputMode = tipo.value === 'C' ? 'numeric' : 'text';
    }
    tipo.addEventListener('change', actualizar);
    actualizar();
}

/** Muestra los errores agrupados en la parte superior del formulario. */
function mostrarErrores(form, errores) {
    let caja = form.querySelector('.errores-js');
    if (!caja) {
        caja = document.createElement('div');
        caja.className = 'errores errores-js';
        form.prepend(caja);
    }
    if (errores.length === 0) {
        caja.remove();
        return true;
    }
    caja.innerHTML = '<strong>Revise los datos:</strong><ul></ul>';
    errores.forEach(e => {
        const li = document.createElement('li');
        li.textContent = e;
        caja.querySelector('ul').appendChild(li);
    });
    caja.scrollIntoView({behavior: 'smooth', block: 'center'});
    return false;
}

const formatoDolar = new Intl.NumberFormat('es-EC', {minimumFractionDigits: 2, maximumFractionDigits: 2});

document.addEventListener('DOMContentLoaded', () => {

    /* --- Buscar por cédula: validar antes de enviar --- */
    document.querySelectorAll('form[data-valida-cedula]').forEach(form => {
        form.addEventListener('submit', ev => {
            const ced = form.querySelector('[name=cedula]').value.trim();
            if (!mostrarErrores(form, cedulaValida(ced) ? [] : ['La cédula ingresada no es válida.'])) ev.preventDefault();
        });
    });

    /* --- Formulario de cliente (RN-001 a RN-004) --- */
    const fc = document.getElementById('frmCliente');
    if (fc) {
        const inputFoto = fc.querySelector('[name=foto]');
        const vista = document.getElementById('vistaFoto');
        inputFoto.addEventListener('change', () => {
            const f = inputFoto.files[0];
            if (f && vista) vista.src = URL.createObjectURL(f);
        });
        enlazarDocumento(fc);
        fc.addEventListener('submit', ev => {
            const errores = [];
            const soloLetras = /^[A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]{2,60}$/;
            const d = validarDocumento(fc.tipoDocumento.value, fc.numeroDocumento.value.trim());
            if (d) errores.push(d);
            if (!soloLetras.test(fc.nombres.value.trim())) errores.push('Nombres: solo letras y espacios, de 2 a 60 caracteres.');
            if (!soloLetras.test(fc.apellidos.value.trim())) errores.push('Apellidos: solo letras y espacios, de 2 a 60 caracteres.');
            if (!/^[\w.+-]+@[\w-]+(\.[\w-]+)*\.[A-Za-z]{2,}$/.test(fc.email.value.trim())) errores.push('El correo electrónico no es válido.');
            const f = inputFoto.files[0];
            if (fc.dataset.nuevo === 'true' && !f) errores.push('La fotografía es obligatoria.');
            if (f && !/\.(jpe?g|png)$/i.test(f.name)) errores.push('La fotografía debe ser JPG, JPEG o PNG.');
            if (f && f.size > 5 * 1024 * 1024) errores.push('La fotografía no puede superar los 5 MB.');
            if (!mostrarErrores(fc, errores)) ev.preventDefault();
        });
    }

    /* --- Filtro de una lista desplegable (elegir el cliente de un pedido) --- */
    document.querySelectorAll('[data-filtra-select]').forEach(caja => {
        const sel = document.getElementById(caja.dataset.filtraSelect);
        const todas = Array.from(sel.options).map(o => ({valor: o.value, texto: o.textContent, elegida: o.selected}));
        caja.addEventListener('input', () => {
            const q = caja.value.trim().toLowerCase();
            const actual = sel.value;
            sel.innerHTML = '';
            todas.filter(o => o.valor === '' || o.texto.toLowerCase().includes(q)).forEach(o => {
                const op = new Option(o.texto, o.valor, false, o.valor === actual);
                sel.add(op);
            });
        });
    });

    /* --- Formulario de pedido: totales en vivo (RF-PED-002 paso 5) --- */
    const fp = document.getElementById('frmPedido');
    if (fp) {
        const iva = parseFloat(fp.dataset.iva);
        const pinta = (id, v) => document.getElementById(id).textContent = '$ ' + formatoDolar.format(v);
        const recalcular = () => {
            let sub = 0;
            fp.querySelectorAll('input[name=sabor]:checked, input[name=cono]:checked, input[name=complementos]:checked')
                .forEach(i => sub += parseFloat(i.dataset.precio));
            sub = Math.round(sub * 100) / 100;
            const vIva = Math.round(sub * iva * 100 + Number.EPSILON) / 100;
            pinta('vSubtotal', sub);
            pinta('vIva', vIva);
            pinta('vTotal', sub + vIva);
            const nombres = [...fp.querySelectorAll('input:checked')].map(i => i.dataset.nombre).filter(Boolean);
            document.getElementById('vElegidos').textContent = nombres.length ? nombres.join(' + ') : 'Nada seleccionado';
        };
        fp.addEventListener('change', recalcular);
        recalcular();
        fp.addEventListener('submit', ev => {
            const errores = [];
            if (!fp.querySelector('input[name=sabor]:checked')) errores.push('Seleccione un sabor de helado.');
            if (!fp.querySelector('input[name=cono]:checked')) errores.push('Seleccione un tipo de cono.');
            if (!mostrarErrores(fp, errores)) ev.preventDefault();
        });
    }

    /* --- Mantenimiento de la carta (RN-012, RN-014) --- */
    const fk = document.getElementById('frmCarta');
    if (fk) {
        const inImg = fk.querySelector('[name=imagen]');
        const vistaImg = document.getElementById('vistaImagen');
        const cod = fk.querySelector('[name=codigo]');
        cod.addEventListener('input', () => cod.value = cod.value.toUpperCase().replace(/[^A-Z]/g, ''));
        inImg.addEventListener('change', () => {
            const f = inImg.files[0];
            if (f && vistaImg) vistaImg.src = URL.createObjectURL(f);
        });
        fk.addEventListener('submit', ev => {
            const errores = [];
            if (!/^[A-Z]{3}$/.test(cod.value.trim())) errores.push('El código debe tener exactamente 3 letras mayúsculas.');
            if (fk.descripcion.value.trim().length < 2) errores.push('La descripción es obligatoria (mínimo 2 caracteres).');
            const precio = fk.precio.value.trim().replace(',', '.');
            if (!/^\d{1,4}(\.\d{1,2})?$/.test(precio) || parseFloat(precio) <= 0) errores.push('El precio debe ser mayor que 0 y tener máximo 2 decimales.');
            const f = inImg.files[0];
            if (f && !/\.(jpe?g|png)$/i.test(f.name)) errores.push('La imagen debe ser JPG, JPEG o PNG.');
            if (f && f.size > 5 * 1024 * 1024) errores.push('La imagen no puede superar los 5 MB.');
            if (!mostrarErrores(fk, errores)) ev.preventDefault();
        });
    }

    /* --- Confirmación antes de anular (RF-PED-005) --- */
    document.querySelectorAll('form[data-confirmar]').forEach(form => {
        form.addEventListener('submit', ev => {
            if (!window.confirm(form.dataset.confirmar)) ev.preventDefault();
        });
    });

    /* --- Cerrar los otros menús al abrir uno --- */
    const menus = document.querySelectorAll('.menu details');
    menus.forEach(d => d.addEventListener('toggle', () => {
        if (d.open) menus.forEach(o => { if (o !== d) o.open = false; });
    }));
    document.addEventListener('click', ev => {
        if (!ev.target.closest('.menu')) menus.forEach(d => d.open = false);
    });
});
