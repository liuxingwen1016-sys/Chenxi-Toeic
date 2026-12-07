/**
 * 乘隙 TOEIC · 领域模型
 */

/** 用户目标与资料（可编辑） */
export interface GoalInfo {
  name: string;
  cetScore: number;
  workYears: number;
  targetScore: number;
  /** 考试日期 yyyy-MM-dd */
  examDate: string;
  /** 是否预留 20 分备考缓冲 */
  bufferOn: boolean;
  commuteMinutes: number;
  lunchMinutes: number;
  nightMinutes: number;
}

/** 自律守护配置 */
export interface GuardConfig {
  enabled: boolean;
  /** 达标线百分比（100 或 80） */
  thresholdPercent: number;
  blockedApps: string[];
  todayDoneMinutes: number;
  todayTotalMinutes: number;
  blockedCount: number;
}

export const DEFAULT_GOAL: GoalInfo = {
  name: '陈工',
  cetScore: 430,
  workYears: 13,
  targetScore: 800,
  examDate: '2027-07-24',
  bufferOn: true,
  commuteMinutes: 60,
  lunchMinutes: 30,
  nightMinutes: 20
};

export const DEFAULT_GUARD: GuardConfig = {
  enabled: true,
  thresholdPercent: 100,
  blockedApps: ['今日头条', '哔哩哔哩', '抖音', '微博'],
  todayDoneMinutes: 32,
  todayTotalMinutes: 60,
  blockedCount: 2
};

export const GUARD_CANDIDATES: string[] = [
  '今日头条', '哔哩哔哩', '抖音', '微博', '小红书', '微信视频号', '王者荣耀'
];
