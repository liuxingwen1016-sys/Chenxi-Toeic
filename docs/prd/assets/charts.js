(function () {
  var initialized = false;

  window.initScoreChart = function () {
    if (initialized) return;
    var el = document.getElementById('chart-score');
    if (!el || !window.echarts) return;
    initialized = true;

    var style = getComputedStyle(document.documentElement);
    var primary = style.getPropertyValue('--primary-color').trim() || '#E85D2A';
    var accent2 = style.getPropertyValue('--accent2').trim() || '#0F766E';
    var ink = style.getPropertyValue('--text-main').trim() || '#221B12';
    var muted = style.getPropertyValue('--text-muted').trim() || '#71685A';
    var rule = style.getPropertyValue('--border-color').trim() || '#E8E1D4';
    var bg = style.getPropertyValue('--bg-secondary').trim() || '#FFFFFF';

    var planData = [[0, 465], [2, 480], [10, 600], [20, 700], [26, 750], [32, 800]];
    var actualData = [[0, 465], [6, 520], [12, 560], [16, 605], [20, 630], [22, 655]];

    var chart = echarts.init(el, null, { renderer: 'svg' });
    chart.setOption({
      animation: false,
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'axis',
        appendToBody: true,
        backgroundColor: bg,
        borderColor: rule,
        textStyle: { color: ink, fontSize: 12 },
        formatter: function (params) {
          var week = params[0].data[0];
          var lines = ['第 ' + week + ' 周'];
          params.forEach(function (p) {
            if (p.seriesName === '目标线') return;
            if (p.value && p.value[1] != null) {
              lines.push(p.marker + p.seriesName + '：' + p.value[1] + ' 分');
            }
          });
          return lines.join('<br/>');
        }
      },
      grid: { left: 52, right: 40, top: 52, bottom: 44 },
      xAxis: {
        type: 'value',
        min: 0,
        max: 32,
        name: '备考周',
        nameLocation: 'middle',
        nameGap: 30,
        nameTextStyle: { color: muted, fontSize: 12 },
        axisLine: { lineStyle: { color: rule } },
        axisTick: { show: false },
        axisLabel: { color: muted, fontSize: 11, formatter: 'W{value}' },
        splitLine: { show: false }
      },
      yAxis: {
        type: 'value',
        min: 400,
        max: 880,
        name: '分数',
        nameTextStyle: { color: muted, fontSize: 12 },
        splitNumber: 5,
        axisLine: { show: false },
        axisLabel: { color: muted, fontSize: 11 },
        splitLine: { lineStyle: { color: rule, type: 'dashed' } }
      },
      series: [
        {
          name: '计划轨迹',
          type: 'line',
          data: planData,
          symbol: 'circle',
          symbolSize: 6,
          lineStyle: { width: 2, type: 'dashed', color: accent2 },
          itemStyle: { color: accent2, borderColor: bg, borderWidth: 2 },
          label: {
            show: true,
            position: 'top',
            color: accent2,
            fontSize: 11,
            fontWeight: 600,
            formatter: function (p) {
              return [10, 20, 26, 32].indexOf(p.data[0]) >= 0 ? p.data[1] + ' 分' : '';
            }
          }
        },
        {
          name: '实际估分',
          type: 'line',
          data: actualData,
          symbol: 'circle',
          symbolSize: 8,
          lineStyle: { width: 3, color: primary },
          itemStyle: { color: primary, borderColor: bg, borderWidth: 2 },
          markPoint: {
            symbol: 'circle',
            symbolSize: 11,
            itemStyle: { color: primary },
            label: { show: true, position: 'top', color: primary, fontSize: 11, fontWeight: 700, formatter: 'W22 · 655 分' },
            data: [{ coord: [22, 655] }]
          }
        },
        {
          name: '目标线',
          type: 'line',
          data: [[0, 800], [32, 800]],
          symbol: 'none',
          lineStyle: { width: 1, type: 'dotted', color: muted, opacity: 0.7 },
          label: { show: true, position: 'end', color: muted, fontSize: 11, formatter: '目标 800' },
          silent: true
        }
      ]
    });

    window.addEventListener('resize', function () { chart.resize(); });
  };
})();
