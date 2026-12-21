/* A physical-column viewer for the lesson's original ASCII records. */
(() => {
  'use strict';
  const panel = document.getElementById('column-lab');
  const data = document.getElementById('column-examples');
  if (!panel || !data) return;
  const records = JSON.parse(data.textContent);
  const selector = document.getElementById('record-selector');
  const number = document.getElementById('column-number');
  const grid = document.getElementById('column-grid');
  const context = document.getElementById('record-context');
  const reading = document.getElementById('column-reading');
  for (const [index, record] of records.entries()) {
    const option = document.createElement('option');
    option.value = String(index);
    option.textContent = `${record.file} · line ${record.line} · ${record.kind}`;
    selector.appendChild(option);
  }
  const initial = records.findIndex(record => record.kind === 'Continuation');
  if (initial >= 0) selector.value = String(initial);

  function render() {
    const record = records[Number(selector.value)];
    const column = Math.max(1, Math.min(80, Math.trunc(Number(number.value) || 1)));
    number.value = String(column);
    grid.replaceChildren();
    for (let col = 1; col <= 80; col++) {
      const value = record.text[col - 1] || ' ';
      const cell = document.createElement('span');
      cell.className = 'column-cell';
      if (col <= 2) cell.classList.add('identifier-zone');
      if (col === 72) cell.classList.add('indicator-zone');
      if (col >= 73) cell.classList.add('sequence-zone');
      if (col === column) cell.classList.add('selected-column');
      cell.title = `Column ${col}: ${value === ' ' ? 'blank' : value}`;
      const label = document.createElement('span');
      label.className = 'column-index';
      label.textContent = String(col);
      const character = document.createElement('span');
      character.className = 'column-character';
      character.textContent = value === ' ' ? '·' : value;
      cell.append(label, character);
      grid.appendChild(cell);
    }
    const value = record.text[column - 1] || ' ';
    reading.textContent = `${record.file}, line ${record.line}, column ${column}: ${value === ' ' ? 'blank' : '“' + value + '”'}.`;
    context.textContent = `${record.kind}: ${record.context}`;
  }
  selector.addEventListener('change', render);
  number.addEventListener('input', render);
  panel.hidden = false;
  render();
})();
