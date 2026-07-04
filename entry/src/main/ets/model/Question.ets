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
