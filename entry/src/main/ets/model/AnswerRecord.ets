/**
 * 答题明细记录 - 每答一题一条
 * 错题本(过滤 wrong)与学习报告(聚合统计)的数据源
 */
import { Category } from '../utils/Constants';

/** 答题明细记录 */
export interface AnswerRecord {
  /** 题目 ID */
  questionId: string;
  /** 是否答对 */
  correct: boolean;
  /** 题目分类 */
  category: Category;
  /** 答题日期 YYYY-MM-DD */
  date: string;
  /** 本题用时(秒) */
  timeSpent: number;
}

/** JSON 反序列化数据接口 */
interface AnswerRecordData {
  questionId?: string;
  correct?: boolean;
  category?: Category;
  date?: string;
  timeSpent?: number;
}

/** 从 JSON 数组反序列化为答题明细列表 */
export function parseAnswerRecords(json: string): AnswerRecord[] {
  const arr = JSON.parse(json) as AnswerRecordData[];
  const list: AnswerRecord[] = [];
  if (arr) {
    for (const item of arr) {
      const r: AnswerRecord = {
        questionId: item?.questionId ?? '',
        correct: item?.correct ?? false,
        category: item?.category ?? 'history',
        date: item?.date ?? '',
        timeSpent: item?.timeSpent ?? 0
      };
      list.push(r);
    }
  }
  return list;
}

/** 错题本条目(由答题明细聚合而来) */
export interface WrongItem {
  /** 题目 ID */
  questionId: string;
  /** 累计答错次数 */
  wrongCount: number;
  /** 最近一次答错日期 YYYY-MM-DD */
  lastWrongDate: string;
  /** 分类 */
  category: Category;
}

/** 已掌握 ID 列表 JSON 反序列化数据接口 */
interface MasteredIdsData {
  ids?: string[];
}

/** 从 JSON 反序列化已掌握题目 ID 列表 */
export function parseMasteredIds(json: string): string[] {
  const obj = JSON.parse(json) as MasteredIdsData;
  return obj?.ids ? obj.ids.slice() : [];
}

/** 分类统计(赛季学习报告用) */
export interface CategoryStat {
  /** 分类 */
  category: Category;
  /** 该分类答题总数 */
  total: number;
  /** 该分类答对数 */
  correct: number;
}

/** 赛季学习报告(按日期范围聚合答题明细) */
export interface SeasonReport {
  /** 答题总数 */
  total: number;
  /** 答对总数 */
  correct: number;
  /** 各分类统计(仅有数据的分类) */
  categoryStats: CategoryStat[];
}
