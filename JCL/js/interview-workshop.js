(() => {
  'use strict';

  const toolbar = document.getElementById('workshop-tools');
  const questions = Array.from(document.querySelectorAll('.jcl-workshop .question'));
  const groups = Array.from(document.querySelectorAll('.workshop-role, .workshop-band'));
  const role = document.getElementById('role-filter');
  const band = document.getElementById('band-filter');
  const evidence = document.getElementById('evidence-filter');
  const search = document.getElementById('question-search');
  const result = document.getElementById('result-count');
  const empty = document.getElementById('empty-results');
  const searchText = new Map(questions.map(question => [question, question.textContent.toLowerCase()]));

  function applyFilters() {
    const terms = search.value.toLowerCase().trim().split(/\s+/).filter(Boolean);
    let shown = 0;
    for (const question of questions) {
      const data = question.dataset;
      question.hidden = (role.value !== 'all' && role.value !== data.role) ||
        (band.value !== 'all' && band.value !== data.band) ||
        (evidence.value !== 'all' && evidence.value !== data.evidence) ||
        !terms.every(term => searchText.get(question).includes(term));
      if (!question.hidden) shown += 1;
    }
    for (const group of groups) {
      group.hidden = !group.querySelector('.question:not([hidden])');
    }
    result.textContent = `Showing ${shown} of ${questions.length} scenarios`;
    empty.hidden = shown > 0;
  }

  function clearFilters() {
    role.value = band.value = evidence.value = 'all';
    search.value = '';
    applyFilters();
  }

  function toggleVisibleAnswers(open) {
    for (const question of questions) {
      if (!question.hidden) question.querySelector('details').open = open;
    }
  }

  function revealLinkedSection(hash) {
    const target = document.getElementById(hash.slice(1));
    if (target?.matches('.workshop-role, .question') && target.hidden) {
      clearFilters();
      target.scrollIntoView({block: 'start'});
    }
  }

  for (const filter of [role, band, evidence]) filter.addEventListener('change', applyFilters);
  search.addEventListener('input', applyFilters);
  document.getElementById('show-answers').addEventListener('click', () => toggleVisibleAnswers(true));
  document.getElementById('hide-answers').addEventListener('click', () => toggleVisibleAnswers(false));
  document.getElementById('reset-filters').addEventListener('click', clearFilters);
  for (const link of document.querySelectorAll('.jcl-workshop .workshop-nav a')) {
    link.addEventListener('click', () => revealLinkedSection(link.hash));
  }
  window.addEventListener('hashchange', () => revealLinkedSection(location.hash));
  toolbar.hidden = false;
  applyFilters();
  revealLinkedSection(location.hash);
})();
