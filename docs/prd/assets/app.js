/* 乘隙 TOEIC 交互 PRD — 应用逻辑（导航 / 页签 / 联动 / 模式切换 / 拖拽缩放） */

/* ---------- 原型页面导航 ---------- */
var PAGE_TAB_MAP = {
  'page-home': 'home',
  'page-scene': 'home',
  'page-learn': 'learn',
  'page-learn-detail': 'learn',
  'page-practice': 'practice',
  'page-practice-quiz': 'practice',
  'page-mock': 'mock',
  'page-mock-report': 'mock',
  'page-profile': 'profile',
  'page-settings': 'profile',
  'page-guard': 'profile'
};

function navigate(pageId) {
  var pages = document.querySelectorAll('#prototypeRoot .page');
  var target = document.getElementById(pageId);
  pages.forEach(function (p) { p.classList.remove('active'); });
  if (target) target.classList.add('active');

  var tabKey = PAGE_TAB_MAP[pageId];
  var tabItems = document.querySelectorAll('#prototypeRoot .tab-item');
  tabItems.forEach(function (item) {
    if (item.getAttribute('data-tab') === tabKey) {
      item.classList.add('active');
    } else {
      item.classList.remove('active');
    }
  });
}

/* ---------- 原型内 Toast ---------- */
var toastTimer = null;
function toastApp(msg) {
  var toast = document.getElementById('appToast');
  if (!toast) return;
  toast.textContent = msg;
  toast.classList.add('show');
  if (toastTimer) clearTimeout(toastTimer);
  toastTimer = setTimeout(function () {
    toast.classList.remove('show');
  }, 2200);
}

/* ---------- 文档页签切换 ---------- */
function switchTab(tabId) {
  var tabBtns = document.querySelectorAll('.tab-bar .tab-btn');
  var tabPanes = document.querySelectorAll('.tab-content-wrapper > .tab-pane');
  tabBtns.forEach(function (btn) {
    if (btn.getAttribute('data-tab') === tabId) btn.classList.add('active');
    else btn.classList.remove('active');
  });
  tabPanes.forEach(function (pane) {
    if (pane.id === tabId) pane.classList.add('active');
    else pane.classList.remove('active');
  });

  var activePane = document.getElementById(tabId);
  if (activePane) ensurePaneVisuals(activePane);
}

/* ---------- Mermaid / ECharts 懒渲染 ---------- */
function ensurePaneVisuals(pane) {
  ensureMermaid(pane);
  if (pane.id === 'tab-design') {
    try { window.initScoreChart && window.initScoreChart(); } catch (e) { /* 忽略 */ }
  }
}

function ensureMermaid(container) {
  if (!container || !window.mermaid) return;
  if (container.getAttribute('data-mermaid-done')) return;
  container.setAttribute('data-mermaid-done', '1');
  var pres = container.querySelectorAll('pre.mermaid');
  if (!pres.length) return;
  try {
    mermaid.initialize({
      startOnLoad: false,
      theme: 'neutral',
      securityLevel: 'loose',
      fontFamily: 'inherit',
      flowchart: { curve: 'basis', padding: 6 }
    });
    mermaid.run({ nodes: Array.prototype.slice.call(pres) });
  } catch (e) { /* 渲染失败保留原文 */ }
}

/* ---------- 原型 → 文档联动 ---------- */
var featureNames = {
  'feature-home': '首页仪表盘',
  'feature-scene': '场景化任务',
  'feature-learn': '学习模块',
  'feature-ai': '端侧大模型',
  'feature-practice': '练习模块',
  'feature-mock': '模考模块',
  'feature-report': '诊断报告',
  'feature-profile': '个人档案',
  'feature-goal': '目标与资料',
  'feature-guard': '自律守护'
};

function linkToFeature(featureId) {
  switchTab('tab-detail');
  window.setTimeout(function () {
    var target = document.getElementById(featureId);
    var wrapper = document.getElementById('tabContentWrapper');
    if (!target || !wrapper) return;

    wrapper.scrollTo({
      top: target.offsetTop - wrapper.offsetTop - 20,
      behavior: 'smooth'
    });

    document.querySelectorAll('.feature-section').forEach(function (s) {
      s.classList.remove('highlight');
    });
    target.classList.add('highlight');
    window.setTimeout(function () { target.classList.remove('highlight'); }, 2500);

    var indicator = document.getElementById('linkIndicator');
    if (!indicator) return;
    indicator.textContent = '→ ' + (featureNames[featureId] || featureId);
    indicator.classList.add('show');
    window.setTimeout(function () { indicator.classList.remove('show'); }, 2000);
  }, 100);
}

/* ---------- 模式切换（预览 / 文本） ---------- */
function buildMilestoneTable() {
  var table = document.createElement('table');
  table.className = 'doc-table';
  table.innerHTML =
    '<thead><tr><th>周次</th><th>里程碑</th><th>计划轨迹</th></tr></thead>' +
    '<tbody>' +
    '<tr><td>W0</td><td>诊断基线</td><td>465 分（起点）</td></tr>' +
    '<tr><td>W10</td><td>600 · 基础重建出口</td><td>600 分</td></tr>' +
    '<tr><td>W20</td><td>700 · 题型攻坚出口</td><td>700 分</td></tr>' +
    '<tr><td>W22</td><td>当前实际</td><td>655 分（低于计划 45 分）</td></tr>' +
    '<tr><td>W26</td><td>750 · 模考归因出口</td><td>750 分</td></tr>' +
    '<tr><td>W32</td><td>800 · 考前达标</td><td>800 分（目标）</td></tr>' +
    '</tbody>';
  return table;
}

function switchMode(mode) {
  var modeBtns = document.querySelectorAll('.mode-toggle .mode-btn');
  modeBtns.forEach(function (b) { b.classList.remove('active'); });

  if (mode === 'text') {
    var textDoc = document.getElementById('textModeDoc');
    var html =
      '<h1>乘隙 TOEIC · 产品方案</h1>' +
      '<p>Version: V1.0 | 2026-12 | 高保真交互原型 + PRD（鸿蒙应用 · 碎片时间托业备考）</p>';

    var panes = document.querySelectorAll('.tab-content-wrapper > .tab-pane');
    panes.forEach(function (pane, i) {
      var clone = pane.cloneNode(true);
      var chartBox = clone.querySelector('#chart-score');
      if (chartBox) {
        var table = buildMilestoneTable();
        chartBox.innerHTML = '';
        chartBox.appendChild(table);
      }
      if (i > 0) html += '<hr class="section-divider">';
      html += clone.innerHTML;
    });

    textDoc.innerHTML = html;
    injectFeaturePrototypes(textDoc);
    ensureMermaid(textDoc);
    document.body.classList.add('text-mode');
    modeBtns[1].classList.add('active');
  } else {
    document.body.classList.remove('text-mode');
    window.scrollTo(0, 0);
    document.body.scrollTop = 0;
    document.documentElement.scrollTop = 0;
    modeBtns[0].classList.add('active');
  }
}

function injectFeaturePrototypes(container) {
  var proto = document.querySelector('.phone-screen');
  if (!proto) return;
  var pages = proto.querySelectorAll('.page');
  var used = new Set();

  container.querySelectorAll('.feature-section').forEach(function (section) {
    var featureId = section.id;
    if (!featureId || used.size >= pages.length) return;

    var matchedPage = null;
    pages.forEach(function (page) {
      if (used.has(page.id)) return;
      var found = false;
      page.querySelectorAll('[data-link]').forEach(function (el) {
        if (el.getAttribute('data-link') === featureId) found = true;
      });
      if (page.getAttribute('data-link') === featureId) found = true;
      if (found) matchedPage = page;
    });
    if (!matchedPage) return;
    used.add(matchedPage.id);

    var clone = matchedPage.cloneNode(true);
    clone.style.position = 'absolute';
    clone.style.top = '0';
    clone.style.left = '0';
    clone.style.right = '0';
    clone.style.bottom = '0';
    clone.style.opacity = '1';
    clone.style.transform = 'none';
    clone.style.display = 'flex';
    clone.style.flexDirection = 'column';
    clone.classList.add('active');
    var tabbar = clone.querySelector('.page-tabbar');
    if (tabbar) tabbar.remove();

    var frame = document.createElement('div');
    frame.style.cssText =
      'width:375px;height:720px;border-radius:32px;overflow:hidden;position:relative;' +
      'background:#FAF7F2;box-shadow:0 2px 12px rgba(0,0,0,0.10);margin:0 auto;';
    frame.appendChild(clone);

    var wrapper = document.createElement('div');
    wrapper.style.cssText =
      'border:1px solid #e8e8e8;border-radius:12px;padding:20px;margin:0 0 16px;background:#fafbfc;overflow-x:auto;';
    wrapper.innerHTML =
      '<div style="font-size:13px;color:#667085;margin-bottom:12px;font-weight:500;">交互原型（可点击）</div>';
    wrapper.appendChild(frame);
    section.insertBefore(wrapper, section.children[1] || null);
  });
}

/* ---------- 联动事件委托（原型根节点） ---------- */
document.addEventListener('DOMContentLoaded', function () {
  var protoRoot = document.getElementById('prototypeRoot');
  if (protoRoot) {
    protoRoot.addEventListener('click', function (event) {
      var el = event.target.closest('[data-link]');
      if (el) linkToFeature(el.getAttribute('data-link'));
    });
  }
  ensurePaneVisuals(document.getElementById('tab-overview'));
});

/* ---------- 左面板拖拽缩放 ---------- */
(function () {
  var handle = document.getElementById('resizeHandle');
  var left = document.querySelector('.left-panel');
  var container = document.querySelector('.main-layout');
  if (!handle || !left || !container) return;

  var isDragging = false;
  handle.addEventListener('mousedown', function () {
    isDragging = true;
    handle.classList.add('active');
    document.body.style.userSelect = 'none';
  });

  document.addEventListener('mousemove', function (event) {
    if (!isDragging) return;
    var rect = container.getBoundingClientRect();
    var pct = ((event.clientX - rect.left) / rect.width) * 100;
    left.style.flex = '0 0 ' + Math.max(25, Math.min(70, pct)) + '%';
    scalePrototype();
  });

  document.addEventListener('mouseup', function () {
    isDragging = false;
    handle.classList.remove('active');
    document.body.style.userSelect = '';
  });

  function scalePrototype() {
    var frame = left.querySelector('.phone-frame');
    if (!frame) return;
    var padding = 20;
    var panelW = left.clientWidth - padding * 2;
    var panelH = left.clientHeight - padding * 2;
    var origW = 375;
    var origH = 720;
    var scale = Math.min(panelW / origW, panelH / origH, 1.2);
    frame.style.transform = 'scale(' + scale + ')';
    frame.style.left = (padding + (panelW - origW * scale) / 2) + 'px';
    frame.style.top = (padding + (panelH - origH * scale) / 2) + 'px';
  }

  window.addEventListener('resize', scalePrototype);
  window.addEventListener('load', scalePrototype);
  setTimeout(scalePrototype, 100);
  setTimeout(scalePrototype, 400);
})();

/* ---------- 自律守护：受限应用勾选 ---------- */
function toggleCheck(el) {
  el.classList.toggle('checked');
  var box = el.querySelector('.g-checkbox');
  if (box) box.textContent = el.classList.contains('checked') ? '✓' : '';
}

/* ---------- 目标编辑：分数步进 ---------- */
function adjustScore(delta) {
  var el = document.getElementById('scoreVal');
  if (!el) return;
  var v = (parseInt(el.textContent, 10) || 800) + delta;
  v = Math.max(450, Math.min(990, v));
  el.textContent = v;
}

/* ---------- 目标编辑：保存并联动首页 ---------- */
function saveGoal() {
  var scoreEl = document.getElementById('scoreVal');
  var score = parseInt(scoreEl ? scoreEl.textContent : '800', 10) || 800;
  var dateInput = document.getElementById('goalDateInput');
  var dateVal = dateInput ? dateInput.value : '';
  var msg = '已保存：目标 ' + score + ' 分';

  if (dateVal) {
    var d = new Date(dateVal + 'T00:00:00');
    var today = new Date();
    today.setHours(0, 0, 0, 0);
    var days = Math.round((d - today) / 86400000);
    if (days > 0) {
      msg += ' · ' + dateVal + ' · 剩 ' + days + ' 天';

      var chip = document.querySelector('#page-home .countdown-chip');
      if (chip) chip.textContent = '倒计时 ' + days + ' 天';
      var homeSub = document.querySelector('#page-home .app-sub');
      if (homeSub) homeSub.textContent = '距考试 ' + days + ' 天 · ' + dateVal;
      var goalTarget = document.querySelector('#page-home .goal-target');
      if (goalTarget) goalTarget.innerHTML = score + '<small> / 990</small>';
      var headChip = document.querySelector('#page-home .head-chip');
      if (headChip) headChip.textContent = '目标 ' + score;
      var profSub = document.querySelector('#page-profile .app-sub');
      if (profSub) profSub.textContent = '目标 ' + score + ' · ' + dateVal + ' · 备考第 22 周';
    }
    msg += ' · 计划已重排';
  }

  toastApp(msg);
  window.setTimeout(function () { navigate('page-home'); }, 1100);
}
