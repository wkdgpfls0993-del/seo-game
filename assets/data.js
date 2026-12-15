/* Supabase 연결과 게임 목록 불러오기 (인트로·관리자 공용)
 * 연결이 안 되면(키 미설정, 네트워크 오류, 서비스 일시 정지) games.js 백업 목록을 쓴다.
 */
(function () {
  var cfg = window.HUB_CONFIG || {};
  var keyOk = cfg.supabaseUrl && cfg.supabaseKey && !/여기에/.test(cfg.supabaseKey);
  var client = null;
  if (keyOk && window.supabase && window.supabase.createClient) {
    client = window.supabase.createClient(cfg.supabaseUrl, cfg.supabaseKey);
  }

  async function loadGames() {
    if (!client) return { games: window.GAMES || [], source: 'backup' };
    try {
      var r = await client.from('games').select('*').order('sort', { ascending: true });
      if (r.error) throw r.error;
      return { games: r.data || [], source: 'db' };
    } catch (e) {
      console.warn('[게임 목록] 데이터베이스를 읽지 못해 백업 목록을 씁니다.', e);
      return { games: window.GAMES || [], source: 'backup' };
    }
  }

  window.HubData = { client: client, configured: !!client, loadGames: loadGames };
})();
