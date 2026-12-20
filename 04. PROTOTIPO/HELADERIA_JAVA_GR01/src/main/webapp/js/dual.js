/* Lista doble «Disponibles / Asignados» con selección múltiple (asignación por perfil). */
document.addEventListener('DOMContentLoaded', function () {
    var form = document.getElementById('frmDual');
    if (!form) return;

    var columnas = {};
    form.querySelectorAll('.dual-col').forEach(function (col) { columnas[col.dataset.lista] = col; });

    function visibles(col) {
        return Array.prototype.filter.call(col.querySelectorAll('.dual-lista li'), function (li) { return !li.hidden; });
    }
    function marcados(col) {
        return col.querySelectorAll('.dual-lista input[type=checkbox]:checked').length;
    }

    function refrescar() {
        Object.keys(columnas).forEach(function (k) {
            var col = columnas[k];
            var total = col.querySelectorAll('.dual-lista li').length;
            var sel = marcados(col);
            col.querySelector('[data-cuenta]').textContent = '(' + sel + ' de ' + total + ')';
            var cab = col.querySelector('[data-todos]');
            var vis = visibles(col);
            var visMarcados = vis.filter(function (li) { return li.querySelector('input').checked; }).length;
            cab.checked = vis.length > 0 && visMarcados === vis.length;
            cab.indeterminate = visMarcados > 0 && visMarcados < vis.length;
        });
        form.querySelectorAll('[data-necesita]').forEach(function (b) { b.disabled = marcados(columnas[b.dataset.necesita]) === 0; });
        form.querySelectorAll('[data-lista-no-vacia]').forEach(function (b) {
            b.disabled = columnas[b.dataset.listaNoVacia].querySelectorAll('.dual-lista li').length === 0;
        });
    }

    form.addEventListener('change', function (ev) {
        var t = ev.target;
        if (t.matches('[data-todos]')) {
            var col = t.closest('.dual-col');
            visibles(col).forEach(function (li) { li.querySelector('input').checked = t.checked; });
        }
        refrescar();
    });

    form.querySelectorAll('.dual-filtro').forEach(function (f) {
        f.addEventListener('input', function () {
            var q = f.value.trim().toLowerCase();
            f.closest('.dual-col').querySelectorAll('.dual-lista li').forEach(function (li) {
                li.hidden = q !== '' && li.textContent.toLowerCase().indexOf(q) === -1;
            });
            refrescar();
        });
    });

    // confirmación por botón (Eliminar / Asignar todos)
    form.addEventListener('submit', function (ev) {
        var b = ev.submitter;
        if (b && b.dataset.confirmarBtn && !window.confirm(b.dataset.confirmarBtn)) ev.preventDefault();
    });

    refrescar();
});
