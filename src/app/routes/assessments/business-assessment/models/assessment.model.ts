export type AssessmentStatus = 'Draft' | 'InProgress' | 'Completed';
export type SectionData = Record<string, any>;

export interface IApiResponse<T> { data: T; message?: string; }
export interface IRef { id: number; name: string; }
export interface IProgress { completed: number; total: number; percent: number; }

export interface IAssessment {
  id: number;
  event_id: number;
  smme: IRef;
  type: IRef;
  category: IRef | null;
  assessor: IRef;
  status: AssessmentStatus;
  score?: number | null;
  date: string;
  started_at: string | null;
  ended_at: string | null;
  summary: string | null;
  notes: string | null;
  checks?: IProgress;
  section_progress: IProgress;
  scorecard: { category: string; weight: number; score: number | null }[];
}

export interface ISectionSummary {
  key: string;
  number: number;
  title: string;
  is_complete: boolean;
}

export interface ISection extends ISectionSummary {
  data: SectionData;
  version: number;
}

export interface ISaveSection {
  data: SectionData;
  mark_complete: boolean;
  version: number;
}

export const STATUS_LABELS: Record<AssessmentStatus, string> = {
  Draft: 'Not started',
  InProgress: 'In-Progress',
  Completed: 'Completed'
};