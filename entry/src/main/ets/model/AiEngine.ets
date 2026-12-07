/**
 * 乘隙 TOEIC · 端侧 AI 引擎（M4）
 * V1 实现：确定性模板讲解引擎（也作为真实端侧大模型的降级兜底层）
 * 接入真实模型时：将 TemplateAiEngine 替换为 HiAI/MindSpore Lite 推理实现，接口保持不变
 */
import { Question, KNOWLEDGE_BASE, KnowledgePoint } from './QuizModel';
import { KnowledgeStat, PhaseInfo } from './DiagnosisEngine';

const RULE_EXPLAIN: Record<string, string> = {
  'passive': '本题考被动语态：be + 过去分词。题干中 by + 施动者提示被动关系，再结合时间状语确定时态。',
  'tense': '本题考时态：since + 过去时间点提示动作从过去持续到现在，用现在完成时 have/has + 过去分词。',
  'agreement': '本题考主谓一致：neither...nor / either...or 采用就近原则，谓语与最近的主语保持一致。',
  'wordform': '本题考词性转换：冠词、介词后需要名词；注意 -tion/-ment/-ance 等名词后缀。',
  'preposition': '本题考介词搭配：表示截止用 by（by the end of），表示在末尾用 at，固定搭配需按商务语境积累。',
  'conjunction': '本题考连词：先判断前后句的逻辑关系（因果/让步/条件），再选对应连词；although 不与 but 连用。',
  'nonfinite': '本题考非谓语：分词作定语时主动用 -ing、被动用 -ed；先判断逻辑主语与动作的主被动关系。',
  'comparative': '本题考比较级：than 前用比较级；单音节 +er，多音节 more + 原级；注意不要双重比较。',
  'detail': '本题考细节信息：题干关键词（时间/人物/地点）与原文一一对应；注意问过去还是未来。',
  'inference': '本题考推断：答案不直接出现，需根据说话人语气与上下文推断隐含信息（工作量、态度、下一步）。',
  'intention': '本题考意图：看首尾句或固定话术（please find attached / I am writing to...）；区分主要意图与细节。',
  'synonym': '本题考同义替换：题干与原文用不同词表达同一意思（attach=send、ship=deliver），定位关键词后找替换。'
};

export class TemplateAiEngine {
  /** 错题讲解（确定性模板，端侧离线可用） */
  explain(q: Question, selected: number): string {
    let text: string = RULE_EXPLAIN[q.explainRule] ?? '本题考察商务语境下的综合理解。';
    const correctOption: string = q.options[q.answer];
    if (selected !== q.answer) {
      const wrongOption: string = q.options[selected];
      text += ' 你选的 ' + wrongOption + ' 是干扰项：' + q.tip + '。';
    }
    text += ' 正确答案是 ' + correctOption + '。';
    return text;
  }

  /** 智能组卷：按薄弱知识点抽取题目 */
  pickQuestions(knowledgeIds: string[], bank: Question[], count: number): Question[] {
    const picked: Question[] = [];
    // 第一轮：按薄弱知识点命中
    for (const q of bank) {
      if (picked.length >= count) {
        break;
      }
      for (const k of knowledgeIds) {
        if (q.knowledge.indexOf(k) >= 0 && picked.indexOf(q) < 0) {
          picked.push(q);
          break;
        }
      }
    }
    // 第二轮：补足余量
    for (const q of bank) {
      if (picked.length >= count) {
        break;
      }
      if (picked.indexOf(q) < 0) {
        picked.push(q);
      }
    }
    return picked;
  }

  /** 诊断摘要（一段人话总结失分原因） */
  diagnosisSummary(stats: KnowledgeStat[]): string {
    const weak: KnowledgeStat[] = [];
    for (const s of stats) {
      if (s.level === 'weak') {
        weak.push(s);
      }
    }
    if (weak.length === 0) {
      return '本场表现稳定，没有明显薄弱点。建议保持当前节奏，按计划推进下一阶段。';
    }
    const names: string[] = [];
    for (const w of weak) {
      names.push(w.name);
    }
    return '主要失分集中在 ' + names.join('、') + '，共涉及 ' + weak.length.toString() +
      ' 个薄弱点。建议优先完成对应知识胶囊，再通过限时练习巩固，预计 3–5 天可明显改善。';
  }

  /** 明日计划生成 */
  tomorrowPlan(weakNames: string[], phase: PhaseInfo): string {
    const parts: string[] = [];
    parts.push('明日通勤：精听 Part 3 对话 ×2（8 分钟 ×2）');
    if (weakNames.length > 0) {
      parts.push('明日午休：知识胶囊「' + weakNames[0] + '」15 分钟 + 限时练习 10 题');
    } else {
      parts.push('明日午休：按阶段重点「' + phase.focus + '」限时练习');
    }
    parts.push('睡前：错题复习 10 分钟 + 整理错因');
    return parts.join('；');
  }

  /** 知识点例句生成（模板，离线） */
  examplesFor(knowledgeId: string): string[] {
    for (const k of KNOWLEDGE_BASE) {
      if (k.id === knowledgeId) {
        return k.examples;
      }
    }
    return ['The report was submitted on time.', 'Please review the attached file.'];
  }

  ruleFor(knowledgeId: string): string {
    for (const k of KNOWLEDGE_BASE) {
      if (k.id === knowledgeId) {
        return k.rule;
      }
    }
    return '按商务场景理解并积累该知识点。';
  }

  pitfallsFor(knowledgeId: string): string[] {
    for (const k of KNOWLEDGE_BASE) {
      if (k.id === knowledgeId) {
        return k.pitfalls;
      }
    }
    return ['结合真题语境记忆', '限时练习中验证掌握程度'];
  }

  knowledgePoint(knowledgeId: string): KnowledgePoint | null {
    for (const k of KNOWLEDGE_BASE) {
      if (k.id === knowledgeId) {
        return k;
      }
    }
    return null;
  }
}

export const aiEngine: TemplateAiEngine = new TemplateAiEngine();
