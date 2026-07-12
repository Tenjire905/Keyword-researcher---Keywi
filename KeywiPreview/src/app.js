import { keywords, projects, competitors, ideas, gapResults, trends, rankingHistory } from './data.js'

const tabs = [
  { id: 'dashboard', icon: '📈', label: 'Dashboard' },
  { id: 'keywords', icon: '🔍', label: 'Keywords' },
  { id: 'projects', icon: '📁', label: 'Projekte' },
  { id: 'research', icon: '💡', label: 'Research' },
  { id: 'settings', icon: '⚙️', label: 'Settings' },
]

const state = {
  screen: 'onboarding',
  tab: 'dashboard',
  onboardingPage: 0,
  selectedKeyword: null,
  selectedProject: null,
  sheet: null,
  toast: null,
  period: '30',
  search: '',
  toggles: { offline: false, notifications: false, serpApi: false, liveActivity: false },
}

const onboardingPages = [
  { title: 'Rankings verfolgen', msg: 'Überwache deine Keyword-Positionen täglich auf Desktop und Mobile – mit historischen Daten und Trends.', icon: '📈' },
  { title: 'Keywords recherchieren', msg: 'Entdecke neue Keyword-Ideen, analysiere Trends und erhalte KI-gestützte Insights.', icon: '💡' },
  { title: 'Die SERPs dominieren', msg: 'Vergleiche Konkurrenten, messe Share of Voice und optimiere deine Sichtbarkeit.', icon: '🏆' },
]

export function init() {
  render()
}

function setScreen(screen, data = {}) {
  Object.assign(state, { screen, ...data })
  if (tabs.find(t => t.id === screen)) state.tab = screen
  render()
}

function showToast(msg) {
  state.toast = msg
  render()
  setTimeout(() => { state.toast = null; render() }, 2000)
}

function showSheet(sheet) {
  state.sheet = sheet
  render()
}

function closeSheet() {
  state.sheet = null
  render()
}

function diffBadge(d) {
  if (d === 0) return ''
  const cls = d > 0 ? 'up' : 'down'
  const arrow = d > 0 ? '↑' : '↓'
  return `<div class="change ${cls}">${arrow} ${Math.abs(d)}</div>`
}

function diffClass(d) {
  if (d <= 30) return 'easy'
  if (d <= 60) return 'medium'
  return 'hard'
}

function oppBadge(o) {
  const labels = { high: 'Hoch', medium: 'Mittel', low: 'Niedrig' }
  return `<span class="badge ${o}">${labels[o]}</span>`
}

function chartSVG(data) {
  const w = 300, h = 120
  const max = Math.max(...data.map(d => d.position))
  const min = Math.min(...data.map(d => d.position))
  const range = max - min || 1
  const points = data.map((d, i) => {
    const x = (i / (data.length - 1)) * w
    const y = h - ((d.position - min) / range) * (h - 20) - 10
    return `${x},${y}`
  }).join(' ')
  return `<svg viewBox="0 0 ${w} ${h}" preserveAspectRatio="none"><polyline points="${points}" fill="none" stroke="url(#grad)" stroke-width="2.5"/><defs><linearGradient id="grad" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#6366F1"/><stop offset="100%" stop-color="#14B8A6"/></linearGradient></defs></svg>`
}

function renderOnboarding() {
  const p = onboardingPages[state.onboardingPage]
  const isLast = state.onboardingPage === onboardingPages.length - 1
  return `
    <div class="screen no-tab onboarding">
      <div class="logo-circle">${p.icon}</div>
      <div class="tagline">Keywi</div>
      <p style="font-size:13px;margin-bottom:8px">Track. Research. Dominate.</p>
      <h2>${p.title}</h2>
      <p>${p.msg}</p>
      <div class="dots">${onboardingPages.map((_, i) => `<div class="dot ${i === state.onboardingPage ? 'active' : ''}"></div>`).join('')}</div>
      ${isLast
        ? `<button class="btn btn-gradient" onclick="window.app.finishOnboarding()">Loslegen</button>`
        : `<button class="btn btn-gradient" onclick="window.app.nextOnboarding()">Weiter</button>
           <button class="btn btn-secondary" style="margin-top:12px" onclick="window.app.finishOnboarding()">Überspringen</button>`}
    </div>`
}

function renderDashboard() {
  const avg = (keywords.reduce((s, k) => s + k.position, 0) / keywords.length).toFixed(1)
  const traffic = keywords.reduce((s, k) => s + k.traffic, 0)
  const up = keywords.filter(k => k.change > 0).length
  const down = keywords.filter(k => k.change < 0).length
  const history = rankingHistory(8, 30)
  return `
    <div class="nav-bar"><h1>Dashboard</h1><div class="nav-actions">
      <button onclick="window.app.setScreen('reports')">📄</button>
      <button onclick="window.app.showToast('Rankings aktualisiert ✓')">🔄</button>
    </div></div>
    <div class="content">
      <div class="glass hero">
        <p class="subtitle">Willkommen zurück</p>
        <h2 style="font-size:20px;margin-bottom:8px">Deine SEO-Übersicht</h2>
        <p style="font-size:12px;color:var(--text-secondary)">🔍 ${keywords.length} Keywords · 📁 ${projects.length} Projekte</p>
      </div>
      <div class="grid-2">
        <div class="metric"><div class="icon">#</div><span class="trend up">↑ 5.2%</span><div class="value">${avg}</div><div class="label">Ø Position</div></div>
        <div class="metric"><div class="icon">👁</div><span class="trend up">↑ 8.4%</span><div class="value">72</div><div class="label">Sichtbarkeit</div></div>
        <div class="metric"><div class="icon">↗</div><span class="trend up">↑ 12%</span><div class="value">${(traffic/1000).toFixed(1)}K</div><div class="label">Geschätzter Traffic</div></div>
        <div class="metric"><div class="icon">↕</div><div class="value">↑${up} ↓${down}</div><div class="label">Bewegungen</div></div>
      </div>
      <div class="segmented">
        <button class="${state.period==='7'?'active':''}" onclick="window.app.setPeriod('7')">7T</button>
        <button class="${state.period==='30'?'active':''}" onclick="window.app.setPeriod('30')">30T</button>
        <button class="${state.period==='90'?'active':''}" onclick="window.app.setPeriod('90')">90T</button>
      </div>
      <div class="card">
        <div class="section-title">Ranking-Trend</div>
        <div class="chart-area"><div class="chart-line">${chartSVG(history)}</div></div>
      </div>
      <div class="card">
        <div class="section-title">Top Movers</div>
        ${keywords.filter(k => k.change !== 0).sort((a,b) => Math.abs(b.change) - Math.abs(a.change)).slice(0, 4).map(k => `
          <div class="list-item" onclick="window.app.openKeyword(${k.id})">
            <div class="info"><h3>${k.term}</h3><p>${k.project}</p></div>
            <div><div class="position">#${k.position}</div>${diffBadge(k.change)}</div>
          </div>`).join('')}
      </div>
    </div>`
}

function renderKeywords() {
  const filtered = keywords.filter(k => k.term.includes(state.search.toLowerCase()))
  return `
    <div class="nav-bar"><h1>Keywords</h1><div class="nav-actions">
      <button onclick="window.app.showSheet('addKeyword')">➕</button>
    </div></div>
    <div class="content">
      <div class="search-bar"><span>🔍</span><input placeholder="Keywords suchen…" value="${state.search}" oninput="window.app.setSearch(this.value)" /></div>
      ${filtered.map(k => `
        <div class="list-item" onclick="window.app.openKeyword(${k.id})">
          <div class="info">
            <h3>${k.term}</h3>
            <p>📍 ${k.location} · ${k.device} · ${k.volume >= 1000 ? (k.volume/1000).toFixed(1)+'K' : k.volume} vol</p>
          </div>
          <div><div class="position">#${k.position}</div>${diffBadge(k.change)}</div>
        </div>`).join('')}
    </div>`
}

function renderKeywordDetail() {
  const k = state.selectedKeyword
  if (!k) return ''
  const history = rankingHistory(k.position, 30)
  return `
    <div class="nav-bar">
      <button class="back" onclick="window.app.setScreen('keywords')">← Keywords</button>
      <div class="nav-actions"><button onclick="window.app.showToast('Exportiert ✓')">↗</button></div>
    </div>
    <div class="content">
      <div class="card">
        <div style="display:flex;justify-content:space-between;align-items:flex-start">
          <div><div class="position" style="font-size:36px">#${k.position}</div>${diffBadge(k.change)}<span class="badge ${diffClass(k.difficulty)}" style="margin-left:8px">${k.difficulty}%</span></div>
          <div style="text-align:right"><p style="font-size:12px;color:var(--text-secondary)">Ziel</p><div class="position">#${k.target}</div></div>
        </div>
      </div>
      <div class="grid-3" style="margin-bottom:12px">
        <div class="metric" style="padding:10px"><div class="value" style="font-size:16px">${k.volume >= 1000 ? (k.volume/1000).toFixed(1)+'K' : k.volume}</div><div class="label">Volume</div></div>
        <div class="metric" style="padding:10px"><div class="value" style="font-size:16px">${k.traffic}</div><div class="label">Traffic</div></div>
        <div class="metric" style="padding:10px"><div class="value" style="font-size:16px">${(k.traffic/k.volume*10000).toFixed(0)}</div><div class="label">Visibility</div></div>
      </div>
      <div class="card">
        <div class="section-title">Ranking-Verlauf</div>
        <div class="chart-area"><div class="chart-line">${chartSVG(history)}</div></div>
      </div>
      <div class="card">
        <div class="section-title">✨ AI Insight</div>
        <p style="font-size:14px;color:var(--text-secondary);line-height:1.5">
          ${k.change > 0 ? `"${k.term}" verbesserte sich um ${k.change} Positionen auf #${k.position}. Fokussiere dich auf interne Verlinkung und Content-Updates."` :
            k.change < 0 ? `"${k.term}" fiel um ${Math.abs(k.change)} Positionen. Prüfe Konkurrenz-Content und aktualisiere die Seite."` :
            `"${k.term}" ist stabil auf #${k.position}. Teste Featured-Snippet-Optimierung für weiteres Wachstum."`}
        </p>
      </div>
    </div>`
}

function renderProjects() {
  return `
    <div class="nav-bar"><h1>Projekte</h1><div class="nav-actions">
      <button onclick="window.app.showSheet('addProject')">➕</button>
    </div></div>
    <div class="content">
      ${projects.map(p => `
        <div class="card" style="cursor:pointer" onclick="window.app.openProject(${p.id})">
          <div style="display:flex;gap:12px;align-items:center">
            <div style="width:40px;height:40px;border-radius:50%;background:${p.color};display:flex;align-items:center;justify-content:center">📁</div>
            <div style="flex:1"><h3 style="font-size:15px">${p.name}</h3><p style="font-size:12px;color:var(--text-secondary)">${p.keywords} keywords · ${p.domain}</p></div>
            <div style="text-align:right"><div class="position">${p.avgPosition}</div><p style="font-size:11px;color:var(--text-secondary)">Ø Pos.</p></div>
          </div>
        </div>`).join('')}
    </div>`
}

function renderProjectDetail() {
  const p = state.selectedProject
  if (!p) return ''
  const pKeywords = keywords.filter(k => k.project === p.name)
  return `
    <div class="nav-bar">
      <button class="back" onclick="window.app.setScreen('projects')">← Projekte</button>
    </div>
    <div class="content">
      <div class="card">
        <p style="color:var(--teal);font-size:14px">🌐 ${p.domain}</p>
        <div class="chip-row" style="margin-top:8px">${p.tags.map(t => `<span class="chip active">${t}</span>`).join('')}</div>
      </div>
      <div class="grid-2">
        <div class="metric"><div class="value">${p.avgPosition}</div><div class="label">Ø Position</div></div>
        <div class="metric"><div class="value">${p.visibility}</div><div class="label">Sichtbarkeit</div></div>
      </div>
      <div class="card">
        <div class="section-title">Konkurrenten</div>
        ${competitors.map(c => `
          <div class="list-item"><div class="info"><h3>${c.domain}</h3></div>
          <div><div class="position">${c.sov}%</div><p style="font-size:11px;color:var(--text-secondary)">Share of Voice</p></div></div>`).join('')}
      </div>
      <div class="card">
        <div class="section-title">Keywords (${pKeywords.length})</div>
        <div class="bar-chart">
          ${pKeywords.slice(0, 5).map(k => `
            <div class="bar-row"><div class="bar-label">${k.term}</div>
            <div class="bar-track"><div class="bar-fill" style="width:${100 - k.position * 2}%"></div></div>
            <div class="position" style="width:30px;font-size:13px">#${k.position}</div></div>`).join('')}
        </div>
      </div>
      <div class="card">
        <div class="section-title">Visibility Heatmap</div>
        <div class="heatmap">${pKeywords.map(k => {
          const intensity = Math.min(1, k.traffic / 500)
          return `<div class="heat-cell" style="background:rgba(20,184,166,${intensity})">${k.position}</div>`
        }).join('')}</div>
      </div>
    </div>`
}

function renderResearch() {
  return `
    <div class="nav-bar"><h1>Research</h1></div>
    <div class="content">
      <div class="card">
        <div class="section-title">Keyword-Ideen Generator</div>
        <div style="display:flex;gap:8px">
          <input class="input" style="margin:0" placeholder="Seed-Keyword eingeben…" id="seedInput" />
          <button class="btn btn-primary" style="width:auto;padding:12px 16px" onclick="window.app.generateIdeas()">✨</button>
        </div>
        <div id="ideasResult"></div>
      </div>
      <div class="card">
        <div class="section-title">Tools</div>
        <div class="list-item" onclick="window.app.setScreen('competitorGap')">
          <div class="info"><h3>🔍 Competitor Gap</h3><p>Finde Keywords, die Konkurrenten ranken</p></div><span>›</span>
        </div>
        <div class="list-item" onclick="window.app.showSheet('contentBrief')">
          <div class="info"><h3>📝 AI Content Brief</h3><p>Generiere Content-Briefs mit KI</p></div><span>›</span>
        </div>
        <div class="list-item" onclick="window.app.setScreen('reports')">
          <div class="info"><h3>📄 Reports</h3><p>PDF- und CSV-Reports exportieren</p></div><span>›</span>
        </div>
      </div>
      <div class="card">
        <div class="section-title">📈 Trends</div>
        ${trends.map(t => `
          <div class="list-item"><div class="info"><h3>${t.name}</h3></div>
          <div class="change ${t.up ? 'up' : 'down'}">${t.up ? '↑' : '↓'} ${t.change}%</div></div>`).join('')}
      </div>
      <div class="card">
        <div class="section-title">Gespeicherte Ideen</div>
        ${ideas.map(i => `
          <div class="list-item"><div class="info"><h3>${i.term}</h3><p>${i.volume} vol · ${i.difficulty}% diff</p></div>
          <div class="change up">↑ ${i.trend}%</div></div>`).join('')}
      </div>
    </div>`
}

function renderCompetitorGap() {
  return `
    <div class="nav-bar">
      <button class="back" onclick="window.app.setScreen('research')">← Research</button>
    </div>
    <div class="content">
      <div class="card">
        <div class="section-title">Competitor Gap Analyse</div>
        <div style="display:flex;gap:8px">
          <input class="input" style="margin:0" placeholder="competitor.com" value="competitor-a.com" />
          <button class="btn btn-primary" style="width:auto;padding:12px 16px" onclick="window.app.showToast('Analyse abgeschlossen ✓')">→</button>
        </div>
      </div>
      <div class="grid-3" style="margin-bottom:12px">
        <div class="metric" style="padding:10px"><div class="value" style="font-size:18px">${gapResults.length}</div><div class="label">Gaps</div></div>
        <div class="metric" style="padding:10px"><div class="value" style="font-size:18px">${gapResults.filter(g=>g.opp==='high').length}</div><div class="label">Hoch</div></div>
        <div class="metric" style="padding:10px"><div class="value" style="font-size:18px">4.8K</div><div class="label">Ø Volume</div></div>
      </div>
      <div class="card">
        <div class="section-title">Ergebnisse</div>
        ${gapResults.map(g => `
          <div class="list-item">
            <div class="info"><h3>${g.term}</h3><p>${g.volume} vol · Konkurrent #${g.compPos} · Du: ${g.yourPos ? '#'+g.yourPos : '—'}</p></div>
            ${oppBadge(g.opp)}
          </div>`).join('')}
      </div>
    </div>`
}

function renderReports() {
  return `
    <div class="nav-bar">
      <button class="back" onclick="window.app.setScreen('dashboard')">← Dashboard</button>
      <h1 style="font-size:20px">Reports</h1>
    </div>
    <div class="content">
      <div class="segmented">
        <button class="active">7T</button><button>30T</button><button>90T</button>
      </div>
      <div class="chip-row">
        <span class="chip active">Alle Projekte</span>
        ${projects.map(p => `<span class="chip">${p.name}</span>`).join('')}
      </div>
      <div class="grid-2">
        <div class="metric"><div class="value">6.8</div><div class="label">Ø Position</div></div>
        <div class="metric"><div class="value">72</div><div class="label">Sichtbarkeit</div></div>
        <div class="metric"><div class="value">3.3K</div><div class="label">Traffic</div></div>
        <div class="metric"><div class="value">${keywords.length}</div><div class="label">Keywords</div></div>
      </div>
      <div class="card">
        <div class="section-title">Traffic nach Keyword</div>
        <div class="bar-chart">
          ${keywords.slice(0, 6).map(k => `
            <div class="bar-row"><div class="bar-label">${k.term}</div>
            <div class="bar-track"><div class="bar-fill" style="width:${k.traffic/9}%"></div></div>
            <span style="font-size:11px;width:35px">${k.traffic}</span></div>`).join('')}
        </div>
      </div>
      <button class="btn btn-primary" onclick="window.app.showToast('PDF Report generiert ✓')">📄 PDF Report generieren</button>
      <button class="btn btn-secondary" style="margin-top:8px" onclick="window.app.showToast('CSV exportiert ✓')">📊 CSV exportieren</button>
    </div>`
}

function renderSettings() {
  return `
    <div class="nav-bar"><h1>Einstellungen</h1></div>
    <div class="content">
      <div class="settings-group">
        <h3>Allgemein</h3>
        <div class="settings-item"><div class="left"><span class="icon">🌐</span> Standard-Location</div><span style="color:var(--text-secondary)">Germany ›</span></div>
        <div class="settings-item"><div class="left"><span class="icon">📴</span> Offline-Modus</div>
          <div class="toggle ${state.toggles.offline?'on':''}" onclick="window.app.toggle('offline')"></div></div>
      </div>
      <div class="settings-group">
        <h3>API</h3>
        <div class="settings-item"><div class="left"><span class="icon">🔗</span> SerpApi verwenden</div>
          <div class="toggle ${state.toggles.serpApi?'on':''}" onclick="window.app.toggle('serpApi')"></div></div>
      </div>
      <div class="settings-group">
        <h3>Benachrichtigungen</h3>
        <div class="settings-item"><div class="left"><span class="icon">🔔</span> Push-Benachrichtigungen</div>
          <div class="toggle ${state.toggles.notifications?'on':''}" onclick="window.app.toggle('notifications')"></div></div>
        <div class="settings-item" onclick="window.app.setScreen('liveActivity')"><div class="left"><span class="icon">📡</span> Live Activities</div><span>›</span></div>
      </div>
      <div class="settings-group">
        <h3>Daten</h3>
        <div class="settings-item" onclick="window.app.setScreen('reports')"><div class="left"><span class="icon">📄</span> Reports</div><span>›</span></div>
        <div class="settings-item" onclick="window.app.showToast('Daten exportiert ✓')"><div class="left"><span class="icon">↗</span> Exportieren</div><span>›</span></div>
      </div>
      <div class="settings-group">
        <h3>Über</h3>
        <div class="settings-item"><div class="left"><span class="icon">ℹ️</span> Version</div><span style="color:var(--text-secondary)">1.0.0</span></div>
      </div>
    </div>`
}

function renderLiveActivity() {
  return `
    <div class="nav-bar">
      <button class="back" onclick="window.app.setScreen('settings')">← Einstellungen</button>
    </div>
    <div class="content">
      <div class="settings-item" style="border-radius:var(--radius-sm);margin-bottom:16px">
        <div class="left"><span class="icon">📡</span> Live Activities aktivieren</div>
        <div class="toggle ${state.toggles.liveActivity?'on':''}" onclick="window.app.toggle('liveActivity')"></div>
      </div>
      <div class="section-title">Vorschau</div>
      <div class="live-card">
        <div class="live-header">
          <span style="font-size:13px;font-weight:700">📈 Keywi</span>
          <span class="live-badge">LIVE</span>
        </div>
        <div class="live-body">
          <div><h3 style="font-size:15px">keyword research tool</h3><p style="font-size:12px;color:var(--text-secondary)">Keywi Blog</p></div>
          <div style="text-align:right"><div class="position" style="font-size:28px">#3</div><div class="change up">↑ 2</div></div>
        </div>
        <div class="live-progress"><div></div></div>
      </div>
      <button class="btn btn-secondary" onclick="window.app.showToast('Live Activity simuliert ✓')">▶ Simulation starten</button>
    </div>`
}

function renderSheet() {
  if (!state.sheet) return ''
  if (state.sheet === 'addKeyword') return `
    <div class="sheet-overlay" onclick="window.app.closeSheet()">
      <div class="sheet" onclick="event.stopPropagation()">
        <div class="sheet-handle"></div>
        <h2 style="margin-bottom:16px">Keyword hinzufügen</h2>
        <input class="input" placeholder="Keyword eingeben…" id="newKeyword" />
        <input class="input" placeholder="Location" value="Germany" />
        <button class="btn btn-primary" onclick="window.app.addKeyword()">Speichern</button>
      </div>
    </div>`
  if (state.sheet === 'addProject') return `
    <div class="sheet-overlay" onclick="window.app.closeSheet()">
      <div class="sheet" onclick="event.stopPropagation()">
        <div class="sheet-handle"></div>
        <h2 style="margin-bottom:16px">Projekt erstellen</h2>
        <input class="input" placeholder="Projektname" />
        <input class="input" placeholder="Domain" />
        <button class="btn btn-primary" onclick="window.app.closeSheet();window.app.showToast('Projekt erstellt ✓')">Speichern</button>
      </div>
    </div>`
  if (state.sheet === 'contentBrief') return `
    <div class="sheet-overlay" onclick="window.app.closeSheet()">
      <div class="sheet" onclick="event.stopPropagation()">
        <div class="sheet-handle"></div>
        <h2 style="margin-bottom:16px">✨ AI Content Brief</h2>
        <input class="input" placeholder="Keyword" value="keyword research" />
        <input class="input" placeholder="Zielgruppe" value="SEO professionals" />
        <button class="btn btn-primary" onclick="window.app.closeSheet();window.app.showToast('Content Brief generiert ✓')">Generieren</button>
        <div class="card" style="margin-top:16px">
          <h3 style="margin-bottom:8px">Content Brief: Keyword Research</h3>
          <p style="font-size:13px;color:var(--text-secondary);line-height:1.6">
            <strong>Outline:</strong><br>• Introduction to keyword research<br>• Best practices for SEO professionals<br>• Tools and resources<br>• FAQ section<br><br>
            <strong>Empfehlung:</strong> Fokus auf E-E-A-T, Featured Snippets, interne Verlinkung.
          </p>
        </div>
      </div>
    </div>`
  return ''
}

function renderTabBar() {
  if (state.screen === 'onboarding' || state.selectedKeyword || state.selectedProject || ['competitorGap','reports','liveActivity'].includes(state.screen)) return ''
  return `<div class="tab-bar">${tabs.map(t => `
    <button class="tab ${state.tab === t.id ? 'active' : ''}" onclick="window.app.setScreen('${t.id}')">
      <span class="icon">${t.icon}</span>${t.label}
    </button>`).join('')}</div>`
}

function render() {
  const app = document.getElementById('app')
  let content = ''
  switch (state.screen) {
    case 'onboarding': content = renderOnboarding(); break
    case 'dashboard': content = renderDashboard(); break
    case 'keywords': content = state.selectedKeyword ? renderKeywordDetail() : renderKeywords(); break
    case 'projects': content = state.selectedProject ? renderProjectDetail() : renderProjects(); break
    case 'research': content = renderResearch(); break
    case 'competitorGap': content = renderCompetitorGap(); break
    case 'reports': content = renderReports(); break
    case 'settings': content = renderSettings(); break
    case 'liveActivity': content = renderLiveActivity(); break
    default: content = renderDashboard()
  }
  const noTab = state.screen === 'onboarding' || state.selectedKeyword || state.selectedProject || ['competitorGap','reports','liveActivity'].includes(state.screen)
  app.innerHTML = `
    <div class="phone">
      ${state.screen !== 'onboarding' ? '<div class="status-bar">Keywi</div>' : ''}
      <div class="screen ${noTab ? 'no-tab' : ''}">${content}</div>
      ${renderTabBar()}
      ${renderSheet()}
      ${state.toast ? `<div class="toast">${state.toast}</div>` : ''}
    </div>`
}

window.app = {
  setScreen: (s) => { state.selectedKeyword = null; state.selectedProject = null; setScreen(s) },
  nextOnboarding: () => { state.onboardingPage++; render() },
  finishOnboarding: () => setScreen('dashboard'),
  openKeyword: (id) => { state.selectedKeyword = keywords.find(k => k.id === id); state.screen = 'keywords'; render() },
  openProject: (id) => { state.selectedProject = projects.find(p => p.id === id); state.screen = 'projects'; render() },
  setSearch: (v) => { state.search = v; render() },
  setPeriod: (p) => { state.period = p; render() },
  showSheet, closeSheet, showToast,
  toggle: (key) => { state.toggles[key] = !state.toggles[key]; render() },
  addKeyword: () => { closeSheet(); showToast('Keyword hinzugefügt ✓') },
  generateIdeas: () => {
    const el = document.getElementById('ideasResult')
    if (el) el.innerHTML = ideas.map(i => `
      <div class="list-item"><div class="info"><h3>${i.term}</h3><p>${i.volume} vol</p></div>
      <span class="badge ${diffClass(i.difficulty)}">${i.difficulty}%</span></div>`).join('')
    showToast('Ideen generiert ✓')
  },
}
