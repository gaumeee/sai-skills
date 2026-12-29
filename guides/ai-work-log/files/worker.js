// AI 작업 기록 보고 창구: 파이어베이스에 쌓인 최근 이틀 기록을 읽기 좋은 글로 돌려줍니다. 읽기만 합니다.
// 비밀값: LOGS_URL(파이어베이스 읽기 주소), READ_KEYS("muse:키,helper:키"처럼 AI마다 하나씩)
const reply = (text, status = 200) => new Response(text + '\n', { status, headers: { 'content-type': 'text/plain; charset=utf-8', 'cache-control': 'no-store', 'x-robots-tag': 'noindex' } });
const hash = async s => new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s)));
async function same(given, real) {
  if (!given || !real) return false;
  const [a, b] = await Promise.all([hash(given), hash(real)]);
  let d = 0; for (let i = 0; i < a.length; i++) d |= a[i] ^ b[i];
  return d === 0;
}
export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    if (req.method !== 'GET' || url.pathname !== '/brief') return reply('없는 주소입니다', 404);
    const given = url.searchParams.get('key') || (req.headers.get('authorization') || '').replace(/^Bearer /, '');
    let who = '';
    for (const pair of (env.READ_KEYS || '').split(',')) {
      const [name, key] = pair.trim().split(':');
      if (await same(given, key)) who = name;
    }
    if (!who) return reply('읽기 키가 맞지 않습니다', 401);
    const res = await fetch(env.LOGS_URL).catch(() => null);
    if (!res || !res.ok) return reply('기록을 가져오지 못했습니다. 잠시 뒤 다시 읽어 주세요', 502);
    const days = await res.json() || {};
    const today = new Intl.DateTimeFormat('sv-SE', { timeZone: env.TIME_ZONE || 'Asia/Seoul' }).format(new Date());
    const out = Object.keys(days).sort().reverse().flatMap(day => Object.entries(days[day]).map(([device, text]) => `# ${day}${day === today ? ' (오늘)' : ''} 작업 기록, ${device}\n\n${text}`));
    if (!days[today]) out.unshift(`오늘(${today}) 기록은 아직 없습니다`);
    console.log('읽음', who);
    return reply(out.join('\n\n'));
  },
};
