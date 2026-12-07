/**
 * 乘隙 TOEIC · 本地存储（Preferences）
 * 目标与资料、自律守护、错题本、学习队列、估分历史、今日进度均保存在设备本地
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { GoalInfo, GuardConfig, DEFAULT_GOAL, DEFAULT_GUARD } from '../model/GoalModel';
import { ScoreRecord } from '../model/DiagnosisEngine';

const STORE_NAME: string = 'chenxi_toeic_store';
const KEY_GOAL: string = 'goal_info';
const KEY_GUARD: string = 'guard_config';
const KEY_WRONG: string = 'wrong_book';
const KEY_QUEUE: string = 'learn_queue';
const KEY_HISTORY: string = 'score_history';
const KEY_PROGRESS: string = 'today_progress';

export interface WrongRecord {
  qid: number;
  date: string;
  selected: number;
}

export interface TodayProgress {
  date: string;
  doneMinutes: number;
}

function getPref(context: common.UIAbilityContext): preferences.Preferences {
  return preferences.getPreferencesSync(context, { name: STORE_NAME });
}

function todayStr(): string {
  const d: Date = new Date();
  const pad = (n: number): string => n < 10 ? '0' + n.toString() : n.toString();
  return d.getFullYear().toString() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
}

/* ---------- 目标与守护 ---------- */

export function loadGoal(context: common.UIAbilityContext): GoalInfo {
  try {
    const str: string = getPref(context).getSync(KEY_GOAL, '') as string;
    if (str !== '') {
      return JSON.parse(str) as GoalInfo;
    }
  } catch (e) {
    console.error('chenxi: loadGoal failed, fallback to default');
  }
  return DEFAULT_GOAL;
}

export function saveGoal(context: common.UIAbilityContext, goal: GoalInfo): void {
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(KEY_GOAL, JSON.stringify(goal));
  pref.flush();
}

export function loadGuard(context: common.UIAbilityContext): GuardConfig {
  try {
    const str: string = getPref(context).getSync(KEY_GUARD, '') as string;
    if (str !== '') {
      return JSON.parse(str) as GuardConfig;
    }
  } catch (e) {
    console.error('chenxi: loadGuard failed, fallback to default');
  }
  return DEFAULT_GUARD;
}

export function saveGuard(context: common.UIAbilityContext, guard: GuardConfig): void {
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(KEY_GUARD, JSON.stringify(guard));
  pref.flush();
}

/* ---------- 错题本 ---------- */

export function loadWrong(context: common.UIAbilityContext): WrongRecord[] {
  try {
    const str: string = getPref(context).getSync(KEY_WRONG, '') as string;
    if (str !== '') {
      return JSON.parse(str) as WrongRecord[];
    }
  } catch (e) {
    console.error('chenxi: loadWrong failed');
  }
  return [];
}

export function saveWrong(context: common.UIAbilityContext, records: WrongRecord[]): void {
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(KEY_WRONG, JSON.stringify(records));
  pref.flush();
}

/* ---------- 学习队列（薄弱知识点） ---------- */

export function loadQueue(context: common.UIAbilityContext): string[] {
  try {
    const str: string = getPref(context).getSync(KEY_QUEUE, '') as string;
    if (str !== '') {
      return JSON.parse(str) as string[];
    }
  } catch (e) {
    console.error('chenxi: loadQueue failed');
  }
  return [];
}

export function saveQueue(context: common.UIAbilityContext, queue: string[]): void {
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(KEY_QUEUE, JSON.stringify(queue));
  pref.flush();
}

/* ---------- 估分历史 ---------- */

export function loadHistory(context: common.UIAbilityContext): ScoreRecord[] {
  try {
    const str: string = getPref(context).getSync(KEY_HISTORY, '') as string;
    if (str !== '') {
      return JSON.parse(str) as ScoreRecord[];
    }
  } catch (e) {
    console.error('chenxi: loadHistory failed');
  }
  return [];
}

export function appendHistory(context: common.UIAbilityContext, record: ScoreRecord): ScoreRecord[] {
  const history: ScoreRecord[] = loadHistory(context);
  history.push(record);
  while (history.length > 12) {
    history.splice(0, 1);
  }
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(KEY_HISTORY, JSON.stringify(history));
  pref.flush();
  return history;
}

/* ---------- 今日进度（自律守护达标判定） ---------- */

export function loadProgress(context: common.UIAbilityContext): TodayProgress {
  try {
    const str: string = getPref(context).getSync(KEY_PROGRESS, '') as string;
    if (str !== '') {
      const p: TodayProgress = JSON.parse(str) as TodayProgress;
      if (p.date === todayStr()) {
        return p;
      }
    }
  } catch (e) {
    console.error('chenxi: loadProgress failed');
  }
  return { date: todayStr(), doneMinutes: 0 };
}

export function addProgress(context: common.UIAbilityContext, minutes: number): TodayProgress {
  const p: TodayProgress = loadProgress(context);
  p.doneMinutes += minutes;
  const pref: preferences.Preferences = getPref(context);
  pref.putSync(KEY_PROGRESS, JSON.stringify(p));
  pref.flush();
  return p;
}
