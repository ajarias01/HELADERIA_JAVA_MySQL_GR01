/* Treeview con casillas de tres estados: marcado, sin marcar o parcial (indeterminado). */
document.addEventListener('DOMContentLoaded', function () {
    var form = document.getElementById('frmArbol');
    if (!form) return;

    var hojas = function (nodo) { return nodo.querySelectorAll('input[name=opcion]'); };

    function refrescar() {
        // cada casilla de nodo refleja a las hojas que contiene
        form.querySelectorAll('details').forEach(function (d) {
            var cb = d.querySelector(':scope > summary input[data-nodo]');
            var hs = hojas(d);
            var marcadas = Array.prototype.filter.call(hs, function (h) { return h.checked; }).length;
            cb.checked = hs.length > 0 && marcadas === hs.length;
            cb.indeterminate = marcadas > 0 && marcadas < hs.length;
            d.querySelector(':scope > summary [data-cuenta]').textContent = '(' + marcadas + ' de ' + hs.length + ')';
        });
        var todas = hojas(form), sel = Array.prototype.filter.call(todas, function (h) { return h.checked; }).length;
        form.querySelector('[data-total]').textContent = sel + ' de ' + todas.length + ' opciones seleccionadas';
    }

    form.addEventListener('change', function (ev) {
        var t = ev.target;
        if (t.matches('input[data-nodo]')) {
            var detalle = t.closest('details');
            hojas(detalle).forEach(function (h) { if (!h.disabled) h.checked = t.checked; });
        }
        refrescar();
    });

    // no abrir/cerrar la rama al marcar su casilla
    form.querySelectorAll('summary input').forEach(function (cb) {
        cb.addEventListener('click', function (ev) { ev.stopPropagation(); });
    });

    form.querySelectorAll('[data-arbol]').forEach(function (b) {
        b.addEventListener('click', function () {
            switch (b.dataset.arbol) {
                case 'expandir': form.querySelectorAll('details').forEach(function (d) { d.open = true; }); break;
                case 'contraer': form.querySelectorAll('details').forEach(function (d) { d.open = d.classList.contains('raiz'); }); break;
                case 'marcar': hojas(form).forEach(function (h) { if (!h.disabled) h.checked = true; }); break;
                case 'desmarcar': hojas(form).forEach(function (h) { if (!h.disabled) h.checked = false; }); break;
            }
            refrescar();
        });
    });

    refrescar();
});
