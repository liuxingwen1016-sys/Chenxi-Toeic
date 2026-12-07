/**
 * 乘隙 TOEIC · 诊断引擎（M3）
 * 判分 → 知识点正确率 → 强/中/弱画像 → 薄弱排序 → 报告数据
 * 只做确定性统计，不依赖模型生成，保证估分可信
 */
import { Question, KNOWLEDGE_BASE } from './QuizModel';

export interface KnowledgeStat {
  id: string;
  name: string;
  total: number;
  correct: number;
  rate: number;
  level: string;
}

export interface ExamReport {
  date: string;
  totalScore: number;
  listening: number;
  reading: number;
  listeningTotal: number;
  readingTotal: number;
  correctCount: number;
  totalCount: number;
  stats: KnowledgeStat[];
  weakIds: string[];
  summary: string;
}

/** 估分历史记录（持久化） */
export interface ScoreRecord {
  date: string;
  total: number;
  listening: number;
  reading: number;
}

export interface PhaseInfo {
  name: string;
  range: string;
  focus: string;
  exit: string;
  doneWeeks: number;
  totalWeeks: number;
}

function round(v: number): number {
  return Math.round(v);
}

/** 生成诊断报告：听力/阅读按正确率线性估算（495 分制），知识点按正确率分档 */
export function buildReport(questions: Question[], answers: number[], date: string): ExamReport {
  let listenCorrect: number = 0;
  let listenTotal: number = 0;
  let readCorrect: number = 0;
  let readTotal: number = 0;
  const statMap: Map<string, KnowledgeStat> = new Map();

  for (let i = 0; i < questions.length; i++) {
    const q: Question = questions[i];
    const selected: number = i < answers.length ? answers[i] : -1;
    const correct: boolean = selected === q.answer;

    if (q.part <= 4) {
      listenTotal++;
      if (correct) {
        listenCorrect++;
      }
    } else {
      readTotal++;
      if (correct) {
        readCorrect++;
      }
    }

    for (const kid of q.knowledge) {
      let stat = statMap.get(kid);
      if (!stat) {
        let name: string = kid;
        for (const k of KNOWLEDGE_BASE) {
          if (k.id === kid) {
            name = k.name;
          }
        }
        stat = { id: kid, name: name, total: 0, correct: 0, rate: 0, level: 'mid' };
        statMap.set(kid, stat);
      }
      stat.total++;
      if (correct) {
        stat.correct++;
      }
    }
  }

  const stats: KnowledgeStat[] = [];
  statMap.forEach((s: KnowledgeStat) => {
    s.rate = s.total > 0 ? round(s.correct * 100 / s.total) : 0;
    if (s.total === 1) {
      s.level = s.correct === 1 ? 'strong' : 'weak';
    } else if (s.rate >= 85) {
      s.level = 'strong';
    } else if (s.rate >= 70) {
      s.level = 'mid';
    } else {
      s.level = 'weak';
    }
    stats.push(s);
  });

  // 薄弱排序：薄弱度 = 错误率×0.5 + 题量反比×0.3 + 题量占比×0.2
  let maxTotal: number = 1;
  for (const s of stats) {
    if (s.total > maxTotal) {
      maxTotal = s.total;
    }
  }
  stats.sort((a: KnowledgeStat, b: KnowledgeStat) => {
    const sa: number = (100 - a.rate) * 0.5 + (1 - a.total / maxTotal) * 0.3 + (a.total / maxTotal) * 0.2;
    const sb: number = (100 - b.rate) * 0.5 + (1 - b.total / maxTotal) * 0.3 + (b.total / maxTotal) * 0.2;
    return sb - sa;
  });

  const weakIds: string[] = [];
  for (const s of stats) {
    if (s.level === 'weak') {
      weakIds.push(s.id);
    }
  }

  const listening: number = listenTotal > 0 ? round(listenCorrect * 495 / listenTotal) : 0;
  const reading: number = readTotal > 0 ? round(readCorrect * 495 / readTotal) : 0;

  return {
    date: date,
    totalScore: listening + reading,
    listening: listening,
    reading: reading,
    listeningTotal: listenTotal,
    readingTotal: readTotal,
    correctCount: listenCorrect + readCorrect,
    totalCount: listenTotal + readTotal,
    stats: stats,
    weakIds: weakIds,
    summary: ''
  };
}

/** 抽取指定知识点相关的题目 */
export function questionsByKnowledge(knowledgeId: string, bank: Question[], count: number): Question[] {
  const picked: Question[] = [];
  for (const q of bank) {
    if (picked.length >= count) {
      break;
    }
    if (q.knowledge.indexOf(knowledgeId) >= 0) {
      picked.push(q);
    }
  }
  return picked;
}

/** 抽取指定题型的题目 */
export function questionsByPart(part: number, bank: Question[], count: number): Question[] {
  const picked: Question[] = [];
  for (const q of bank) {
    if (picked.length >= count) {
      break;
    }
    if (q.part === part) {
      picked.push(q);
    }
  }
  return picked;
}
