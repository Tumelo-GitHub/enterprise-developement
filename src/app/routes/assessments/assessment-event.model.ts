export type EventStatus = 'requested' | 'scheduled' | 'completed' | 'postponed' | 'cancelled';

export interface Participant {
  type: 'bdsp' | 'smme' | 'other';
  name: string;
  role: string;
}

export interface AssessmentEvent {
  id: number;
  smme: number;
  smmeName: string;
  programme: string;
  assessment_date: string;
  status: EventStatus;
  related_assessments?: string;
  scheduled_by?: string;
  participants: Participant[];
}