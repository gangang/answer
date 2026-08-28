/**
 * 全局常量定义
 */

/** 题目分类 */
export type Category = 'history' | 'literature' | 'math' | 'geo' | 'entertainment' | 'life' | 'science';

/** 题目类型 */
export type QuestionType = 'single' | 'multi' | 'judge';

/** 阶段 ID */
export type StageId = 'bronze' | 'silver' | 'gold' | 'platinum' | 'diamond' | 'king';

/** 获取分类显示名 */
export function getCategoryName(cat: Category): string {
  switch (cat) {
    case 'history': return '历史人文';
    case 'literature': return '文学典籍';
    case 'math': return '数理逻辑';
    case 'geo': return '地理常识';
    case 'entertainment': return '影视娱乐';
    case 'life': return '生活常识';
    case 'science': return '科学百科';
    default: return '';
  }
}

/** 获取分类图标 */
export function getCategoryIcon(cat: Category): string {
  switch (cat) {
    case 'history': return '🏛';
    case 'literature': return '📚';
    case 'math': return '🔢';
    case 'geo': return '🌍';
    case 'entertainment': return '🎬';
    case 'life': return '🚗';
    case 'science': return '🔬';
    default: return '';
  }
}

/** 所有分类列表 */
export const ALL_CATEGORIES: Category[] = ['history', 'literature', 'math', 'geo', 'entertainment', 'life', 'science'];

/** 每日免费复活卡数量 */
export const DAILY_REVIVE_CARDS = 1;

/** 每日分享复活卡数量 */
export const SHARE_REVIVE_CARDS = 1;

/** 每天最多获得复活卡数（登录 + 分享） */
export const MAX_DAILY_REVIVE = 2;

/** 用户至少选择的分类数 */
export const MIN_CATEGORIES = 3;

/** 赛季起始日期（第一个周一）ISO 格式 */
export const SEASON_START_DATE = '2026-07-06';

/** 赛季时长（天） */
export const SEASON_DURATION_DAYS = 30;

/** 本地题库数（= 最大赛季数，赛季封顶于此；发版新增 questions_sN.json 时同步 +1） */
export const SEASON_COUNT = 8;

/** 赛季题库文件名：questions_s1.json / questions_s2.json ... */
export function getQuestionsFile(seasonId: number): string {
  return `questions_s${seasonId}.json`;
}

/** 题库兜底文件名（按赛季文件加载失败时回退） */
export const FALLBACK_QUESTIONS_FILE = 'questions_s1.json';

/** Preferences 存储名 */
export const PREFS_NAME = 'wisdom_quiz_prefs';

/** 用户资料 key */
export const KEY_USER_PROFILE = 'user_profile';

/** 用户进度 key */
export const KEY_USER_PROGRESS = 'user_progress';

/** 赛季信息 key */
export const KEY_SEASON_INFO = 'season_info';

/** 赛季历史记录 key */
export const KEY_SEASON_HISTORIES = 'season_histories';

/** 答题明细记录 key */
export const KEY_ANSWER_RECORDS = 'answer_records';

/** 答题明细容量上限(超出截断最旧记录) */
export const MAX_ANSWER_RECORDS = 2000;

/** 已掌握错题 ID 列表 key(错题本移出标记) */
export const KEY_MASTERED_IDS = 'mastered_question_ids';
