/**
 * 乘隙 TOEIC · 计划引擎（M1：目标 → 倒计时 / 里程碑 / 阶段 / 场景任务）
 * 规则来源：PRD「里程碑与阶段规则」「场景与时间规则」
 */
import { GoalInfo } from './GoalModel';

export const PLAN_WEEKS: number = 32;
const DAY_MS: number = 86400000;

/** 初始估分基线（由 CET-4 430 + 工作年限退化估算，待首次模考校准） */
export const BASELINE_SCORE: number = 465;

export interface Milestone {
  score: number;
  week: number;
  label: string;
}

export interface PhaseInfo {
  name: string;
  range: string;
  focus: string;
  exit: string;
  doneWeeks: number;
  totalWeeks: number;
}

export interface SceneTask {
  scene: string;
  iconText: string;
  time: string;
  title: string;
  desc: string;
}

export function parseDate(dateStr: string): Date {
  const parts: string[] = dateStr.split('-');
  return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
}

export function formatDate(date: Date): string {
  const pad = (n: number): string => n < 10 ? '0' + n.toString() : n.toString();
  return date.getFullYear().toString() + '-' + pad(date.getMonth() + 1) + '-' + pad(date.getDate());
}

/** 距考试天数（不含当天，过期返回 0） */
export function daysUntil(examDate: string): number {
  const target: number = parseDate(examDate).getTime();
  const now: Date = new Date();
  const today: number = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  const diff: number = Math.round((target - today) / DAY_MS);
  return diff > 0 ? diff : 0;
}

/** 当前备考周（1–32；未开始返回 0） */
export function currentWeek(examDate: string): number {
  const start: number = parseDate(examDate).getTime() - PLAN_WEEKS * 7 * DAY_MS;
  const now: Date = new Date();
  const today: number = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  const diff: number = Math.round((today - start) / DAY_MS);
  if (diff < 0) {
    return 0;
  }
  const wk: number = Math.floor(diff / 7) + 1;
  return wk > PLAN_WEEKS ? PLAN_WEEKS : wk;
}

/** 里程碑四档：W10 基础重建出口 / W20 题型攻坚出口 / W26 模考归因出口 / W32 考前达标 */
export function buildMilestones(goal: GoalInfo): Milestone[] {
  const t: number = goal.targetScore;
  const ms: Milestone[] = [];
  ms.push({ score: Math.max(500, t - 200), week: 10, label: '基础重建出口' });
  ms.push({ score: Math.max(600, t - 100), week: 20, label: '题型攻坚出口' });
  ms.push({ score: Math.max(650, t - 50), week: 26, label: '模考归因出口' });
  ms.push({ score: t, week: 32, label: '考前达标' });
  return ms;
}

/** 当前阶段（含出口条件与进度） */
export function currentPhase(goal: GoalInfo): PhaseInfo {
  const wk: number = currentWeek(goal.examDate);
  if (wk <= 2) {
    return {
      name: '诊断期', range: 'W1–W2', focus: '2 套官方真题计时诊断，建立基线',
      exit: '得到听力/阅读单项分与错题分布', doneWeeks: Math.max(0, wk), totalWeeks: 2
    };
  }
  if (wk <= 10) {
    return {
      name: '阶段一 · 基础重建', range: 'W3–W10', focus: 'Part 2 精听 + Part 5 语法点逐周攻',
      exit: 'P5 正确率 ≥ 85% 且 P2 ≥ 80%', doneWeeks: wk - 2, totalWeeks: 8
    };
  }
  if (wk <= 20) {
    return {
      name: '阶段二 · 题型攻坚', range: 'W11–W20', focus: 'Part 3/4 预读 + Part 7 限时阅读',
      exit: 'P2 ≥ 90% 且 P7 做完错 ≤ 8 题', doneWeeks: wk - 10, totalWeeks: 10
    };
  }
  if (wk <= 26) {
    return {
      name: '阶段三 · 模考归因', range: 'W21–W26', focus: '每周 1 套全真模考 + 错因归类',
      exit: '总分稳定 ≥ 700 且错因分布稳定', doneWeeks: wk - 20, totalWeeks: 6
    };
  }
  return {
    name: '阶段四 · 冲刺', range: 'W27–W32', focus: '每周 2 套模考 + 错题三轮复习',
    exit: '近 3 次模考 ≥ 780', doneWeeks: Math.min(wk - 26, 6), totalWeeks: 6
  };
}

/** 按场景生成今日任务（通勤=听 / 午休=学+练 / 睡前=复习+计划） */
export function todayTasks(goal: GoalInfo): SceneTask[] {
  const tasks: SceneTask[] = [];
  tasks.push({
    scene: 'listen', iconText: '听', time: '8:20–9:20',
    title: '通勤 · 地铁 ' + goal.commuteMinutes.toString() + ' 分钟',
    desc: '精听 Part 3 对话 ×2 · 单词语音卡 ' + Math.round(goal.commuteMinutes / 3).toString() + ' 词'
  });
  tasks.push({
    scene: 'noon', iconText: '学', time: '12:30–13:00',
    title: '午休 · ' + goal.lunchMinutes.toString() + ' 分钟',
    desc: '语法胶囊：非谓语动词 + 限时练习 10 题'
  });
  tasks.push({
    scene: 'night', iconText: '眠', time: '22:30–23:00',
    title: '睡前 · ' + goal.nightMinutes.toString() + ' 分钟',
    desc: '错题复习 + AI 生成明日计划'
  });
  return tasks;
}
