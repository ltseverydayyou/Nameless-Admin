
(() => {
  const root = document.documentElement;
  const theme = document.querySelector('#theme');
  const media = matchMedia('(prefers-color-scheme: dark)');
  const dark = () => root.dataset.theme === 'dark' || (!root.dataset.theme && media.matches);
  try { const saved = localStorage.getItem('na-pages-theme'); if (['light','dark'].includes(saved)) root.dataset.theme = saved; } catch {}
  const sync = () => { theme.textContent = dark() ? 'Light theme' : 'Dark theme'; };
  sync();
  theme.addEventListener('click', () => {
    root.dataset.theme = dark() ? 'light' : 'dark';
    try { localStorage.setItem('na-pages-theme', root.dataset.theme); } catch {}
    sync();
  });
  media.addEventListener?.('change', sync);
  document.querySelectorAll('main table').forEach(table => {
    const wrap = document.createElement('div'); wrap.className = 'table-wrap';
    table.before(wrap); wrap.append(table);
  });
  document.querySelectorAll('.copy').forEach(btn => btn.addEventListener('click', async () => {
    const code = btn.closest('.codebox').querySelector('code').textContent;
    try {
      await navigator.clipboard.writeText(code);
      btn.textContent = 'Copied';
    } catch { btn.textContent = 'Select text to copy'; }
    setTimeout(() => { btn.textContent = 'Copy'; }, 1800);
  }));
})();
