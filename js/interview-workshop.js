/* Module 16: progressive enhancement; all questions and answers exist in HTML. */
(() => {
  'use strict';
  const toolbar = document.getElementById('workshop-tools');
  if (!toolbar) return;
  const cards = Array.from(document.querySelectorAll('.question'));
  const role = document.getElementById('role-filter');
  const band = document.getElementById('band-filter');
  const kind = document.getElementById('kind-filter');
  const evidence = document.getElementById('evidence-filter');
  const search = document.getElementById('question-search');
  const includeCommon = document.getElementById('include-common');
  const revisionOnly = document.getElementById('revision-only');
  const count = document.getElementById('result-count');
  const empty = document.getElementById('empty-results');
  const storageKey = 'mainframe-mastery-module16-review-v1';
  let review = {};
  let canSave = true;
  try { review = JSON.parse(localStorage.getItem(storageKey) || '{}'); }
  catch { canSave = false; }
  if (!review || typeof review !== 'object' || Array.isArray(review)) review = {};
  const searchText = new Map(cards.map(card => [card, card.textContent.toLowerCase()]));

  function applyFilters() {
    const terms = search.value.trim().toLowerCase().split(/\s+/).filter(Boolean);
    let shown = 0;
    for (const card of cards) {
      const data = card.dataset;
      const roleMatch = role.value === 'all' || data.role === role.value ||
        (includeCommon.checked && role.value !== 'common' && data.role === 'common');
      const match = roleMatch && (band.value === 'all' || data.band === band.value) &&
        (kind.value === 'all' || (kind.value === 'scenario-code' ? data.kind !== 'concept' : data.kind === kind.value)) &&
        (evidence.value === 'all' || data.provenance === evidence.value) &&
        (!revisionOnly.checked || review[card.id] === 'revise') &&
        terms.every(term => searchText.get(card).includes(term));
      card.hidden = !match;
      if (match) shown++;
    }
    count.textContent = `Showing ${shown} of ${cards.length} questions`;
    empty.hidden = shown !== 0;
    includeCommon.disabled = role.value === 'all' || role.value === 'common';
  }

  function saveReview() {
    try { localStorage.setItem(storageKey, JSON.stringify(review)); canSave = true; }
    catch { canSave = false; }
    document.getElementById('save-note').textContent = canSave ?
      'Self-check marks are saved in this browser. The full Markdown bank is available below.' :
      'Self-check marks work for this session; this browser is not saving them.';
  }

  for (const card of cards) {
    const control = card.querySelector('.review-select');
    const saved = review[card.id];
    if (['new', 'revise', 'ready'].includes(saved)) control.value = saved;
    control.addEventListener('change', () => {
      review[card.id] = control.value;
      saveReview();
      applyFilters();
    });
    card.querySelector('.self-check').hidden = false;
  }
  [role, band, kind, evidence, includeCommon, revisionOnly].forEach(el => el.addEventListener('change', applyFilters));
  search.addEventListener('input', applyFilters);
  document.getElementById('reset-filters').addEventListener('click', () => {
    role.value = band.value = kind.value = evidence.value = 'all';
    search.value = '';
    includeCommon.checked = true;
    revisionOnly.checked = false;
    applyFilters();
  });
  document.getElementById('show-answers').addEventListener('click', () => {
    cards.filter(card => !card.hidden).forEach(card => { card.querySelector('details').open = true; });
  });
  document.getElementById('hide-answers').addEventListener('click', () => {
    cards.filter(card => !card.hidden).forEach(card => { card.querySelector('details').open = false; });
  });
  document.getElementById('print-questions').addEventListener('click', () => {
    cards.filter(card => !card.hidden).forEach(card => { card.querySelector('details').open = true; });
    window.print();
  });

  // A direct question URL must reveal its target even if filters previously hid it.
  function revealHashTarget() {
    const id = decodeURIComponent(location.hash.slice(1));
    const target = document.getElementById(id);
    if (!target || !target.classList.contains('question')) return;
    if (target.hidden) document.getElementById('reset-filters').click();
    target.querySelector('details').open = true;
    target.scrollIntoView({block:'start'});
  }
  window.addEventListener('hashchange', revealHashTarget);
  document.querySelectorAll('a[href^="#C"],a[href^="#D"],a[href^="#M"],a[href^="#P"]').forEach(link => {
    link.addEventListener('click', event => {
      const target = document.getElementById(link.getAttribute('href').slice(1));
      if (!target || !target.classList.contains('question')) return;
      event.preventDefault();
      if (target.hidden) document.getElementById('reset-filters').click();
      target.querySelector('details').open = true;
      history.replaceState(null, '', '#' + target.id);
      target.scrollIntoView({block:'start'});
    });
  });
  toolbar.hidden = false;
  applyFilters();
  if (!canSave) document.getElementById('save-note').textContent = 'Self-check marks work for this session; this browser is not saving them.';
  revealHashTarget();
})();
