/**
 * 答题判定纯函数（无状态，便于单测）
 */
import { Question } from '../model/Question';

/**
 * 判定答案是否正确：多选需与正确答案完全一致（数量 + 内容），不计顺序
 */
export function checkAnswer(question: Question, selected: number[]): boolean {
  if (selected.length !== question.answer.length) {
    return false;
  }
  const selectedSet = new Set<number>(selected);
  for (const idx of question.answer) {
    if (!selectedSet.has(idx)) {
      return false;
    }
  }
  return true;
}

/**
 * 标记每个选项的展示状态：
 * 0=normal 1=selected 2=correct 3=wrong
 * 提交后：正确项=2，错选项=3，未选正确项=2，其余=0
 */
export function markOptionStates(question: Question, selected: number[]): number[] {
  const selectedSet = new Set<number>(selected);
  const states: number[] = [];
  for (let i = 0; i < question.options.length; i++) {
    const isCorrect = question.answer.includes(i);
    const isSelected = selectedSet.has(i);
    if (isCorrect) {
      states.push(2);
    } else if (isSelected) {
      states.push(3);
    } else {
      states.push(0);
    }
  }
  return states;
}
