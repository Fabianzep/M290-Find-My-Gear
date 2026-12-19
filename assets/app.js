// FindMyGear – kleines JavaScript. Die Seite funktioniert auch ohne JavaScript.
document.addEventListener('DOMContentLoaded', () => {
  // Sicherheitsabfrage vor dem Löschen
  document.querySelectorAll('form.js-confirm').forEach((form) => {
    form.addEventListener('submit', (ev) => {
      if (!window.confirm(form.dataset.confirm || 'Wirklich löschen?')) ev.preventDefault();
    });
  });

  // Produktformular: nur die Felder der gewählten Kategorie anzeigen
  const kategorie = document.querySelector('.js-kategorie');
  if (kategorie) {
    const zeigen = () => {
      const wert = kategorie.querySelector('input:checked')?.value;
      document.querySelectorAll('.subtyp').forEach((box) => { box.hidden = box.dataset.kategorie !== wert; });
    };
    kategorie.addEventListener('change', zeigen);
    zeigen();
  }
});
