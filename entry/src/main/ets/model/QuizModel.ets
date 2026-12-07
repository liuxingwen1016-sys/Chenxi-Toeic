/**
 * 乘隙 TOEIC · 题库与知识点模型（M2）
 * 题目预映射知识点（语法点 / 词汇域 / 技能），供诊断引擎做确定性统计
 */

export interface Question {
  id: number;
  part: number;
  typeName: string;
  stem: string;
  options: string[];
  /** 正确选项下标 0-3 */
  answer: number;
  /** 关联知识点 id（1-3 个） */
  knowledge: string[];
  /** 讲解规则 id（模板讲解引擎用） */
  explainRule: string;
  /** 干扰项提示 */
  tip: string;
}

export interface KnowledgePoint {
  id: string;
  name: string;
  category: string;
  rule: string;
  examples: string[];
  pitfalls: string[];
}

/** 答题会话（练习 / 模考共用） */
export interface QuizSession {
  mode: string;
  title: string;
  totalSeconds: number;
  questions: Question[];
}

/** 知识点库 */
export const KNOWLEDGE_BASE: KnowledgePoint[] = [
  {
    id: 'passive', name: '被动语态', category: '语法',
    rule: 'be + 过去分词。看到 by + 施动者、或主语是动作承受者时用被动；时间状语决定时态。',
    examples: ['The report was completed by the marketing team.', 'The invoice will be sent tomorrow.'],
    pitfalls: ['看到 by 就选被动，但先确认逻辑主语', '时态与语态要同时判断']
  },
  {
    id: 'tense', name: '时态', category: '语法',
    rule: 'since/for + 时间段 → 现在完成时；last Friday/yesterday → 一般过去时；tomorrow → 一般将来时。',
    examples: ['Ms. Lee has worked here since 2015.', 'The meeting was held last Friday.'],
    pitfalls: ['since 后接过去时间点用完成时', 'since 引导从句时主句用完成时']
  },
  {
    id: 'agreement', name: '主谓一致', category: '语法',
    rule: 'neither...nor / either...or 就近原则；主语 + 介词短语时看主语核心词。',
    examples: ['Neither the manager nor his assistants support the plan.', 'The cost of the tickets is high.'],
    pitfalls: ['注意倒装与插入语干扰', '集合名词单复数看语义']
  },
  {
    id: 'wordform', name: '词性转换', category: '语法',
    rule: '冠词/介词后接名词；形容词修饰名词；副词修饰动词或形容词。',
    examples: ['The installation of the software takes two weeks.', 'We need a careful review.'],
    pitfalls: ['名词后缀 -tion/-ment/-ance', '形容词后缀 -al/-ive/-able']
  },
  {
    id: 'preposition', name: '介词搭配', category: '语法',
    rule: 'by the end of（截止）、at the end of（在…末尾）、on time（准时）、in time（及时）。',
    examples: ['Submit reports by the end of each month.', 'The train arrived on time.'],
    pitfalls: ['固定搭配按商务语境记忆', 'at/in/on 与时间大小层级']
  },
  {
    id: 'conjunction', name: '连词', category: '语法',
    rule: 'Although + 让步（尽管）、Because + 原因、Unless + 否定条件（除非）、If + 条件。',
    examples: ['Although the weather was bad, the flight departed on time.', 'Unless you register, you cannot attend.'],
    pitfalls: ['although 不与 but 连用', '前后句逻辑关系决定连词']
  },
  {
    id: 'nonfinite', name: '非谓语动词', category: '语法',
    rule: '分词作定语：主动用 -ing、被动用 -ed；不定式表目的，分词表伴随或结果。',
    examples: ['The documents submitted yesterday need review.', 'The manager attending the meeting is from HQ.'],
    pitfalls: ['having done 表示先于主句动作发生', '判断逻辑主语与动作的主被动']
  },
  {
    id: 'comparative', name: '比较级', category: '语法',
    rule: 'than 前用比较级（-er 或 more + 原级）；三者以上用最高级 + the。',
    examples: ['Sales are higher than last quarter.', 'This is the most profitable year.'],
    pitfalls: ['多音节词用 more/most', '不要重复使用 more higher']
  },
  {
    id: 'synonym', name: '同义替换', category: '技能',
    rule: '题干与原文用不同词表达同一意思：purchase = buy、ship = deliver、annual = yearly。',
    examples: ['attach = include/enclose', 'reschedule = postpone/put off'],
    pitfalls: ['同义替换是 Part 7 推断题的核心', '优先定位题干关键词再找替换']
  },
  {
    id: 'inference', name: '推断题', category: '技能',
    rule: '答案不直接出现，需要根据说话人语气与上下文推断态度、意图或隐含信息。',
    examples: ['"That means overtime" 隐含工作量增加', '"It should be here by Friday" 暗示未到达'],
    pitfalls: ['推断基于原文，不要脑补', '注意转折词 but/however 后的信息']
  },
  {
    id: 'detail', name: '细节定位', category: '技能',
    rule: '带着题干关键词回原文扫描定位，答案通常在定位句或其前后一句。',
    examples: ['日期、数字、人名、地点是高频定位词', 'NOT 题型注意反向排除'],
    pitfalls: ['数字题注意单位换算', '多篇材料先判断信息来源']
  },
  {
    id: 'intention', name: '意图题', category: '技能',
    rule: '问 purpose/why：看开头第一句或结尾请求句；邀请、通知、邮件各有固定话术。',
    examples: ['I am writing to confirm...（确认意图）', 'Please find attached...（附件说明意图）'],
    pitfalls: ['意图题答案常在首尾句', '区分主要意图与次要细节']
  }
];

/** 内置题库（M2 精简版，后续可扩充/替换为授权内容） */
export const QUESTION_BANK: Question[] = [
  {
    id: 1, part: 5, typeName: 'Part 5 句子填空',
    stem: 'The quarterly report ___ by the marketing team last Friday.',
    options: ['completed', 'was completed', 'completing', 'to complete'],
    answer: 1, knowledge: ['passive', 'tense'], explainRule: 'passive',
    tip: 'by the marketing team 提示施动者，last Friday 提示过去时'
  },
  {
    id: 2, part: 5, typeName: 'Part 5 句子填空',
    stem: 'Ms. Lee ___ for the company since 2015.',
    options: ['works', 'has worked', 'worked', 'was working'],
    answer: 1, knowledge: ['tense'], explainRule: 'tense',
    tip: 'since 2015 提示从过去持续到现在'
  },
  {
    id: 3, part: 5, typeName: 'Part 5 句子填空',
    stem: 'Neither the manager nor his assistants ___ the new policy.',
    options: ['support', 'supports', 'supporting', 'to support'],
    answer: 0, knowledge: ['agreement'], explainRule: 'agreement',
    tip: 'neither...nor 就近原则，assistants 是复数'
  },
  {
    id: 4, part: 5, typeName: 'Part 5 句子填空',
    stem: 'The ___ of the new software will take about two weeks.',
    options: ['install', 'installed', 'installation', 'installing'],
    answer: 2, knowledge: ['wordform'], explainRule: 'wordform',
    tip: '冠词 The 后需要名词'
  },
  {
    id: 5, part: 5, typeName: 'Part 5 句子填空',
    stem: 'All employees must submit their reports ___ the end of each month.',
    options: ['in', 'by', 'on', 'at'],
    answer: 1, knowledge: ['preposition'], explainRule: 'preposition',
    tip: '截止时间用 by；in the end 意为最终'
  },
  {
    id: 6, part: 5, typeName: 'Part 5 句子填空',
    stem: '___ the weather was bad, the flight departed on time.',
    options: ['Because', 'Although', 'Unless', 'If'],
    answer: 1, knowledge: ['conjunction'], explainRule: 'conjunction',
    tip: '天气差却准点起飞，前后是让步关系'
  },
  {
    id: 7, part: 5, typeName: 'Part 5 句子填空',
    stem: 'The documents ___ yesterday need to be reviewed again.',
    options: ['submitting', 'submitted', 'to submit', 'submit'],
    answer: 1, knowledge: ['nonfinite'], explainRule: 'nonfinite',
    tip: 'documents 是被提交，用过去分词作定语'
  },
  {
    id: 8, part: 5, typeName: 'Part 5 句子填空',
    stem: "This quarter's sales are ___ than last quarter's.",
    options: ['high', 'higher', 'highest', 'more high'],
    answer: 1, knowledge: ['comparative'], explainRule: 'comparative',
    tip: 'than 提示比较级'
  },
  {
    id: 9, part: 2, typeName: 'Part 2 应答问题',
    stem: 'When will the shipment arrive?',
    options: ['It should be here by Friday.', 'It was sent last week.', 'The supplier is in Shanghai.'],
    answer: 0, knowledge: ['detail'], explainRule: 'detail',
    tip: '问时间，答时间；B 答的是过去，C 答的是地点'
  },
  {
    id: 10, part: 2, typeName: 'Part 2 应答问题',
    stem: 'Who is responsible for the new project?',
    options: ['The deadline is next month.', 'Mr. Chen is in charge.', 'It will start on Monday.'],
    answer: 1, knowledge: ['detail'], explainRule: 'detail',
    tip: 'who 问人，只有 B 给出人物'
  },
  {
    id: 11, part: 2, typeName: 'Part 2 应答问题',
    stem: 'Would you like to reschedule the meeting?',
    options: ['At 2 p.m.', 'In Room 302.', 'Yes, that works for me.'],
    answer: 2, knowledge: ['intention'], explainRule: 'intention',
    tip: 'would you like 是提议，需表态接受或拒绝'
  },
  {
    id: 12, part: 2, typeName: 'Part 2 应答问题',
    stem: 'Why was the order delayed?',
    options: ['The supplier ran out of stock.', 'It will be shipped today.', 'Please sign here.'],
    answer: 0, knowledge: ['detail'], explainRule: 'detail',
    tip: 'why 问原因，答库存不足'
  },
  {
    id: 13, part: 3, typeName: 'Part 3 简短对话',
    stem: 'M: The client wants to move the launch date forward.\nW: That means we will need to work overtime.',
    options: ['The launch will be delayed.', 'The workload will increase.', 'The client will visit the office.', 'The date will stay the same.'],
    answer: 1, knowledge: ['inference'], explainRule: 'inference',
    tip: 'move forward 提前 + work overtime 加班 → 工作量增加'
  },
  {
    id: 14, part: 3, typeName: 'Part 3 简短对话',
    stem: 'W: Have you booked the conference room?\nM: Not yet. Let me check if Room 302 is available.',
    options: ['The room is already booked.', 'He will check the availability.', 'The meeting has been canceled.', 'The room is too small.'],
    answer: 1, knowledge: ['inference'], explainRule: 'inference',
    tip: 'not yet + check if available → 还没订，准备去查'
  },
  {
    id: 15, part: 7, typeName: 'Part 7 阅读理解',
    stem: 'Email: Dear Mr. Wang, please find attached the invoice for the goods shipped on March 2. If you have any questions, feel free to contact me.',
    options: ['To request a payment.', 'To send an invoice.', 'To complain about a delay.', 'To arrange a meeting.'],
    answer: 1, knowledge: ['intention', 'synonym'], explainRule: 'intention',
    tip: 'find attached 附上发票 = 发送发票；attach 与 send 同义替换'
  },
  {
    id: 16, part: 7, typeName: 'Part 7 阅读理解',
    stem: 'Notice: The office will be closed from December 25 to January 1 for annual maintenance. Staff should work from home during this period.',
    options: ['For 8 days.', 'For 3 days.', 'For a week.', 'Until January 2.'],
    answer: 0, knowledge: ['detail'], explainRule: 'detail',
    tip: '12/25 至 1/1 含首尾共 8 天；work from home 提示不放假'
  },
  {
    id: 17, part: 7, typeName: 'Part 7 阅读理解',
    stem: 'Memo: All employees are required to attend the safety training on Friday. The session will start at 9 a.m. in the main hall.',
    options: ['To announce a holiday.', 'To invite employees to a party.', 'To require attendance at a training.', 'To report a safety issue.'],
    answer: 2, knowledge: ['intention', 'synonym'], explainRule: 'intention',
    tip: 'required to attend = 必须参加；require 与 must 同义'
  }
];
