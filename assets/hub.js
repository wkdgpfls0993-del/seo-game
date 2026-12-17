/* 인트로 페이지와 관리자 페이지가 함께 쓰는 카드·팝업 그리기 */
(function () {
  /* 의견 보내기: 해냄에듀 사회 카카오톡 채널 1:1 채팅 */
  var FEEDBACK_URL = 'https://pf.kakao.com/_SWWBX/chat';

  function feedbackLink(label, cls) {
    return '<a class="btn btn-feedback ' + (cls || '') + '" href="' + FEEDBACK_URL + '" target="_blank" rel="noopener">' +
      '<img class="kakao-ico" src="assets/kakao.svg" alt="" aria-hidden="true">' + label + '</a>';
  }

  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }

  function chips(list, cls) {
    if (!list || !list.length) return '';
    return '<ul class="chips">' + list.map(function (t) {
      return '<li class="chip ' + (cls || '') + '">' + esc(t) + '</li>';
    }).join('') + '</ul>';
  }

  function playButton(g) {
    if (g.status === 'live' && g.url) {
      return '<a class="btn btn-play" href="' + esc(g.url) + '" target="_blank" rel="noopener">▶ 플레이</a>';
    }
    return '<span class="btn btn-play" aria-disabled="true">곧 공개</span>';
  }

  /* 공개 중인 게임을 앞에, 곧 공개를 뒤에. 같은 상태끼리는 목록 순서 그대로. 숨김은 제외. */
  function visible(games) {
    var live = games.filter(function (g) { return g.status === 'live'; });
    var soon = games.filter(function (g) { return g.status === 'soon'; });
    return live.concat(soon);
  }

  function cardHTML(g, no) {
    var soon = g.status !== 'live';
    return '' +
      '<article class="card' + (soon ? ' is-soon' : '') + '" data-id="' + esc(g.id) + '">' +
        '<div class="card-tab">GAME ' + String(no).padStart(2, '0') + '</div>' +
        '<div class="card-body">' +
          '<div class="card-thumb">' +
            (g.thumb ? '<img src="' + esc(g.thumb) + '" alt="' + esc(g.title) + ' 게임 첫 화면" loading="lazy">' : '') +
            (soon ? '<div class="soon-stamp"><span>곧 공개</span></div>' : '') +
          '</div>' +
          '<div class="card-info">' +
            '<h3 class="card-title">' + esc(g.title) + '</h3>' +
            chips(g.subjects) +
            '<div class="card-actions">' +
              '<button type="button" class="btn" data-detail="' + esc(g.id) + '">자세히 보기</button>' +
              playButton(g) +
            '</div>' +
          '</div>' +
        '</div>' +
      '</article>';
  }

  function detailHTML(g) {
    var soon = g.status !== 'live';
    return '' +
      '<div class="detail-thumb">' +
        '<button type="button" class="detail-close" data-close aria-label="닫기">×</button>' +
        (g.thumb ? '<img src="' + esc(g.thumb) + '" alt="' + esc(g.title) + ' 게임 첫 화면">' : '') +
        (soon ? '<div class="soon-stamp"><span>곧 공개</span></div>' : '') +
      '</div>' +
      '<div class="detail-body">' +
        '<h2 class="detail-title" id="detail-title">' + esc(g.title) + '</h2>' +
        '<p class="detail-desc">' + esc(g.description) + '</p>' +
        '<dl class="detail-meta">' +
          (g.subjects && g.subjects.length ? '<dt>연계 과목</dt><dd>' + chips(g.subjects) + '</dd>' : '') +
          (g.modes && g.modes.length ? '<dt>진행 방식</dt><dd>' + chips(g.modes, 'is-mode') + '</dd>' : '') +
        '</dl>' +
        '<div class="detail-actions">' +
          playButton(g) +
        '</div>' +
        '<p class="detail-feedback">써 보신 소감이나 고칠 점이 있나요? ' +
          '<a href="' + FEEDBACK_URL + '" target="_blank" rel="noopener"><img class="kakao-ico" src="assets/kakao.svg" alt="" aria-hidden="true">이 게임에 대한 의견 보내기</a></p>' +
      '</div>';
  }

  /* 팝업 하나를 만들어 두고 내용만 바꿔 끼운다 */
  function setupDetail(getGame) {
    var dlg = document.createElement('dialog');
    dlg.className = 'detail';
    dlg.setAttribute('aria-labelledby', 'detail-title');
    document.body.appendChild(dlg);

    dlg.addEventListener('click', function (e) {
      if (e.target === dlg || e.target.closest('[data-close]')) dlg.close();
    });

    document.addEventListener('click', function (e) {
      var b = e.target.closest('[data-detail]');
      if (!b) return;
      var g = getGame(b.getAttribute('data-detail'));
      if (!g) return;
      dlg.innerHTML = detailHTML(g);
      dlg.classList.toggle('is-soon', g.status !== 'live');
      dlg.showModal();
      dlg.querySelector('[data-close]').focus();
    });
    return dlg;
  }

  window.Hub = { FEEDBACK_URL: FEEDBACK_URL, feedbackLink: feedbackLink, esc: esc, visible: visible, cardHTML: cardHTML, detailHTML: detailHTML, setupDetail: setupDetail };
})();
