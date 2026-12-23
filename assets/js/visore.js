// Visore delle foto della gallery: si apre dai link dentro [data-visore].
// Frecce, Esc e scorrimento col dito. Senza JavaScript il link apre la foto.
(function () {
  var visore, img, testo, foto = [], n = 0;

  function crea() {
    visore = document.createElement('dialog');
    visore.className = 'visore';
    visore.setAttribute('aria-label', 'Visore foto');
    visore.innerHTML =
      '<button type="button" class="visore-chiudi" aria-label="Chiudi">×</button>' +
      '<button type="button" class="visore-prec" aria-label="Foto precedente">‹</button>' +
      '<img alt=""><button type="button" class="visore-succ" aria-label="Foto successiva">›</button>' +
      '<p><span></span> · <a target="_blank" rel="noopener" class="no-mark-external">Apri originale</a></p>';
    document.body.appendChild(visore);
    img = visore.querySelector('img');
    testo = visore.querySelector('p span');
    visore.addEventListener('click', function (e) {
      if (e.target.closest('.visore-prec')) mostra(n - 1);
      else if (e.target.closest('.visore-succ')) mostra(n + 1);
      else if (e.target === visore || e.target.closest('.visore-chiudi')) visore.close();
    });
    visore.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowLeft') mostra(n - 1);
      if (e.key === 'ArrowRight') mostra(n + 1);
    });
    visore.addEventListener('close', function () { img.removeAttribute('src'); });
    var x = null;
    visore.addEventListener('touchstart', function (e) {
      x = e.touches.length === 1 ? e.touches[0].clientX : null;
    }, { passive: true });
    visore.addEventListener('touchend', function (e) {
      if (x === null) return;
      var d = e.changedTouches[0].clientX - x;
      if (Math.abs(d) > 50) mostra(n + (d < 0 ? 1 : -1));
      x = null;
    });
  }

  function mostra(i) {
    n = (i + foto.length) % foto.length;
    img.src = foto[n].href;
    img.alt = foto[n].querySelector('img').alt;
    testo.textContent = (n + 1) + ' di ' + foto.length;
    visore.querySelector('a').href = foto[n].href;
    new Image().src = foto[(n + 1) % foto.length].href;
  }

  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('[data-visore] a');
    if (!a || e.ctrlKey || e.metaKey || e.shiftKey || !window.HTMLDialogElement) return;
    e.preventDefault();
    e.stopPropagation();
    if (!visore) crea();
    foto = Array.prototype.slice.call(a.closest('[data-visore]').querySelectorAll('a'));
    mostra(foto.indexOf(a));
    visore.showModal();
  }, true);
})();
