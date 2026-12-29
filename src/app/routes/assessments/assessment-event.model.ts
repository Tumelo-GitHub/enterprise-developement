export enum EventStatus {
  Requested = 'Requested',
  Scheduled = 'Scheduled',
  Postponed = 'Postponed',
  Completed = 'Completed',
  Cancelled = 'Cancelled',
}

export interface Participant {
  type: 'bdsp' | 'smme' | 'other';
  id?: number;
  name: string;
  role: string;
}

export interface AssessmentEvent {
  id: number;
  smme: {
    id: number,
    name: string
  };
  programme: {
    id: number,
    name: string
  };
  assessment_date: string;
  status: EventStatus;
  related_assessments?: number[];
  scheduled_by: string;
  scheduled_date: string;
  status_comment?: string;
  participants: Participant[];
}

