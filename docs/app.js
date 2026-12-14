const t=document.getElementById('themeToggle');if(t)t.addEventListener('click',()=>{const c=document.documentElement.getAttribute('data-theme')==='light'?'dark':'light';document.documentElement.setAttribute('data-theme',c);try{localStorage.setItem('theme',c);}catch(e){}});

let qMode = 'double';
const QUOTES = [
  { id: 'unquoted', lbl: 'Unquoted $file (Bug!)', code: 'cp $file /tmp/', out: 'Argv split into 2 files: ["my", "report.csv"] -> cp: cannot stat "my": No such file!' },
  { id: 'single', lbl: "Single '$file'", code: "echo '$file'", out: 'Literal text printed: $file (variables do NOT expand inside single quotes).' },
  { id: 'double', lbl: 'Double "$file"', code: 'cp "$file" /tmp/', out: 'Safe single arg preserved: ["my report.csv"] -> copied cleanly!' },
  { id: 'array', lbl: 'Array "${arr[@]}"', code: 'for f in "${files[@]}"; do ...', out: 'Iterates safely over each array element preserving spaces & newlines.' },
];
document.getElementById('quoteTabs').innerHTML = QUOTES.map((q) => `<button type="button" class="seg-btn ${q.id==='double'?'active':''}" data-id="${q.id}">${q.lbl}</button>`).join('');
document.getElementById('quoteTabs').querySelectorAll('.seg-btn').forEach((b) => b.addEventListener('click', () => { qMode = b.dataset.id; renderQuote(); }));

function renderQuote() {
  document.getElementById('quoteTabs').querySelectorAll('.seg-btn').forEach((b) => b.classList.toggle('active', b.dataset.id === qMode));
  const q = QUOTES.find((x) => x.id === qMode);
  document.getElementById('quoteOut').textContent = `file="my report.csv"\n$ ${q.code}\n\nResult:\n${q.out}`;
}

const CRON_MAP = {
  '*/5 * * * *': 'Runs every 5 minutes (minute */5, all hours/days)',
  '0 2 * * *': 'Runs daily at 02:00 AM UTC (minute 0, hour 2)',
  '0 0 * * 0': 'Runs weekly on Sunday at midnight 00:00 UTC',
};
function renderCli() {
  const v = document.getElementById('optV').checked ? ' -v' : '';
  const d = document.getElementById('optD').checked ? ' -d' : '';
  const e = document.getElementById('optEnv').value;
  const cr = document.getElementById('cronSel').value;
  document.getElementById('cliOut').textContent = `$ ./getopts_template.sh${v}${d} -e ${e}\nParsed:\n  ENV="${e}"\n  VERBOSE=${!!v}\n  DRY_RUN=${!!d}\n\nCron "${cr}":\n  -> ${CRON_MAP[cr]}`;
}
['optV', 'optD', 'optEnv', 'cronSel'].forEach((id) => document.getElementById(id).addEventListener('change', renderCli));

const MODS = [
  ['00_linux_commands_basics', 'Core Linux cmds, strict-mode walkthrough & script_template.sh'],
  ['01_shell_basics_and_quoting', 'vars_quoting_arrays.sh & getopts_template.sh'],
  ['02_users_permissions_and_files', 'acl_umask_lab.sh + safe find -print0 batching'],
  ['03_pipelines_and_log_rotation', 'rotate_logs.sh (gzip retention) & env_template_render.sh'],
  ['04_systemd_cron_and_watchdogs', 'health_watchdog.sh, watchdog.service & watchdog.timer'],
];
document.getElementById('modGrid').innerHTML = MODS.map(([m, d]) => `<div class="card"><strong>${m}</strong><span>${d}</span></div>`).join('');

renderQuote();
renderCli();
