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

const BASH_CMDS = [
  { fam: 'Linux', cmd: 'pwd && ls -lhA && cd -', use: 'Navigate dirs & inspect hidden files + sizes' },
  { fam: 'Linux', cmd: 'mkdir -p && cp -a && mv && rm -rf', use: 'Core file & directory management commands' },
  { fam: 'Linux', cmd: 'grep -rnE "ERR" /var/log && find . -name "*.sh"', use: 'Search text inside files or locate scripts recursively' },
  { fam: 'Linux', cmd: 'chmod 0750 script.sh && chown user:grp file', use: 'Set executable bits & ownership safely' },
  { fam: 'Linux', cmd: 'ps aux | ss -tulpn | df -h | free -m', use: 'Check running processes, ports, disk & memory' },
  { fam: 'Linux', cmd: 'tar -czf archive.tar.gz dir/ && gzip app.log', use: 'Bundle and compress backups & logs' },
  { fam: 'Bash', cmd: '#!/usr/bin/env bash && set -euo pipefail', use: 'Strict mode: fail immediately on errors, unset vars & pipe fails' },
  { fam: 'Bash', cmd: 'trap cleanup EXIT INT TERM', use: 'Guarantee temp dirs/locks clean up even on crash' },
  { fam: 'Bash', cmd: 'for f in "${files[@]}"; do ...; done', use: 'Iterate arrays safely without word splitting on spaces' },
  { fam: 'Bash', cmd: 'while IFS= read -r line; do ...; done < f', use: 'Read files line by line without stripping backslashes' },
  { fam: 'Bash', cmd: 'if [[ -f "$cfg" ]]; then ...; fi', use: 'Safe Bash test conditionals with double brackets' },
  { fam: 'Bash', cmd: 'getopts ":e:vd" opt', use: 'POSIX CLI flag & argument option parser' },
  { fam: 'Bash', cmd: 'local msg="$1"', use: 'Scope helper function variables strictly inside functions' },
  { fam: 'Bash', cmd: '${VAR:-default} / ${VAR:?err}', use: 'Parameter expansion for safe defaults & required checks' },
  { fam: 'Automation', cmd: 'systemctl status watchdog.timer', use: 'Check systemd unit / timer scheduling health' },
  { fam: 'Automation', cmd: 'journalctl -u watchdog -n 50 -f', use: 'Tail structured systemd service logs live' },
  { fam: 'Automation', cmd: 'crontab -e && crontab -l', use: 'Edit or list scheduled user cron jobs' },
  { fam: 'Automation', cmd: 'flock -n /tmp/job.lock ./run.sh', use: 'Prevent overlapping cron executions atomically' },
];
let bFam = 'All';
document.getElementById('bashCmdTabs').innerHTML = ['All', 'Linux', 'Bash', 'Automation'].map((f) => `<button type="button" class="seg-btn ${f==='All'?'active':''}" data-f="${f}">${f}</button>`).join('');
document.getElementById('bashCmdTabs').querySelectorAll('.seg-btn').forEach((b) => b.addEventListener('click', () => { bFam = b.dataset.f; renderBashCmds(); }));
document.getElementById('bashSearch').addEventListener('input', renderBashCmds);
function renderBashCmds() {
  document.getElementById('bashCmdTabs').querySelectorAll('.seg-btn').forEach((b) => b.classList.toggle('active', b.dataset.f === bFam));
  const q = document.getElementById('bashSearch').value.trim().toLowerCase();
  const list = BASH_CMDS.filter((c) => (bFam === 'All' || c.fam === bFam) && (!q || c.cmd.toLowerCase().includes(q) || c.use.toLowerCase().includes(q)));
  document.getElementById('bashCmdGrid').innerHTML = list.map((c) => `<div class="card"><strong>${c.fam}</strong><code>${c.cmd}</code><span>${c.use}</span></div>`).join('');
}

const REPO = 'https://github.com/amirthaganeshp/linux-bash-automation-lab/tree/main';
const MODS = [
  ['00_linux_commands_basics', '9 Automation Principles + Bash anatomy walkthrough & template'],
  ['01_shell_basics_and_quoting', 'vars_quoting_arrays.sh & getopts_template.sh'],
  ['02_users_permissions_and_files', 'acl_umask_lab.sh + safe find -print0 batching'],
  ['03_pipelines_and_log_rotation', 'rotate_logs.sh (gzip retention) & env_template_render.sh'],
  ['04_systemd_cron_and_watchdogs', 'health_watchdog.sh, watchdog.service & watchdog.timer'],
  ['05_daily_automation_playbooks', '10 daily use cases: workspace, dotfiles, downloads, ffmpeg, exif, udev, alerts'],
];
document.getElementById('modGrid').innerHTML = MODS.map(([m, d]) => `<a class="card" href="${REPO}/${m}" target="_blank" rel="noopener"><strong>${m} ↗</strong><span>${d}</span></a>`).join('');

renderBashCmds();
renderQuote();
renderCli();
