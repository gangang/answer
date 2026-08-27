/**
 * 题目数据模型
 */
import { Category, QuestionType, StageId } from '../utils/Constants';

/** 题目接口 */
export interface Question {
  /** 唯一 ID */
  id: string;
  /** 所属阶段 */
  stage: StageId;
  /** 分类 */
  category: Category;
  /** 题型 */
  type: QuestionType;
  /** 难度 1-6 */
  difficulty: number;
  /** 题干 */
  question: string;
  /** 选项数组 */
  options: string[];
  /** 正确答案索引数组 */
  answer: number[];
  /** 答案解析 */
  explanation: string;
  /** 知识标签 */
  tags: string[];
}

/** 题型判定工具（消除各处 type 字符串重复判断） */
export class QuestionModel {
  /** 是否单选式交互（单选 + 判断都是单选行为） */
  static isSingleChoice(q: Question): boolean {
    return q.type === 'single' || q.type === 'judge';
  }

  /** 是否多选 */
  static isMulti(q: Question): boolean {
    return q.type === 'multi';
  }

  /** 是否判断题 */
  static isJudge(q: Question): boolean {
    return q.type === 'judge';
  }

  /** 题型展示标签 */
  static getTypeLabel(q: Question): string {
    switch (q.type) {
      case 'single': return '📝 单选题';
      case 'multi': return '📝 多选题';
      case 'judge': return '✓✗ 判断题';
      default: return '📝';
    }
  }
}
