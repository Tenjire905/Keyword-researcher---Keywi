export const keywords = [
  { id: 1, term: 'keyword research tool', position: 3, change: 2, volume: 12500, traffic: 890, difficulty: 45, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
  { id: 2, term: 'seo ranking tracker', position: 7, change: -1, volume: 8200, traffic: 420, difficulty: 52, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
  { id: 3, term: 'google position checker', position: 12, change: 3, volume: 6100, traffic: 180, difficulty: 38, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
  { id: 4, term: 'serp analysis tool', position: 5, change: 0, volume: 4800, traffic: 310, difficulty: 61, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
  { id: 5, term: 'content marketing strategy', position: 15, change: -2, volume: 22000, traffic: 650, difficulty: 42, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
  { id: 6, term: 'local seo berlin', position: 2, change: 1, volume: 1900, traffic: 380, difficulty: 28, location: 'Berlin', device: 'mobile', project: 'Local SEO Berlin', target: 5 },
  { id: 7, term: 'ai content brief', position: 6, change: 4, volume: 5400, traffic: 410, difficulty: 47, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
  { id: 8, term: 'competitor keyword analysis', position: 4, change: 0, volume: 3600, traffic: 240, difficulty: 58, location: 'Germany', device: 'desktop', project: 'Keywi Blog', target: 10 },
]

export const projects = [
  { id: 1, name: 'Keywi Blog', domain: 'keywi.app', keywords: 8, avgPosition: 6.8, visibility: 72, color: '#6366F1', tags: ['SEO', 'Content'] },
  { id: 2, name: 'Local SEO Berlin', domain: 'keywi.app/berlin', keywords: 2, avgPosition: 5.5, visibility: 65, color: '#14B8A6', tags: ['Local SEO'] },
]

export const competitors = [
  { domain: 'competitor-a.com', sov: 28.5, position: 8.2 },
  { domain: 'industry-leader.com', sov: 22.1, position: 5.4 },
  { domain: 'seo-tools.io', sov: 18.7, position: 11.3 },
]

export const ideas = [
  { term: 'seo automation tools', volume: 4200, difficulty: 44, trend: 12.5 },
  { term: 'voice search optimization', volume: 6800, difficulty: 51, trend: 28.3 },
  { term: 'how to improve domain authority', volume: 9100, difficulty: 39, trend: 5.2 },
  { term: 'competitor backlink analysis', volume: 3400, difficulty: 62, trend: -3.1 },
]

export const gapResults = [
  { term: 'seo audit checklist', volume: 7800, compPos: 3, yourPos: null, opp: 'high' },
  { term: 'keyword difficulty checker', volume: 5400, compPos: 5, yourPos: 18, opp: 'high' },
  { term: 'backlink analysis tool', volume: 4200, compPos: 2, yourPos: null, opp: 'high' },
  { term: 'content gap analysis', volume: 3100, compPos: 7, yourPos: 22, opp: 'medium' },
  { term: 'serp feature tracker', volume: 2800, compPos: 4, yourPos: null, opp: 'high' },
]

export const trends = [
  { name: 'AI SEO Tools', change: 34.2, up: true },
  { name: 'Voice Search', change: 18.7, up: true },
  { name: 'Zero-Click Searches', change: 5.3, up: false },
  { name: 'E-E-A-T Content', change: 22.1, up: true },
]

export function rankingHistory(position, days = 30) {
  const data = []
  let pos = position + 3
  for (let i = days; i >= 0; i--) {
    pos = Math.max(1, Math.min(50, pos + (Math.random() > 0.5 ? -1 : 1) * Math.floor(Math.random() * 2)))
    data.push({ day: i, position: pos })
  }
  data[data.length - 1].position = position
  return data
}
