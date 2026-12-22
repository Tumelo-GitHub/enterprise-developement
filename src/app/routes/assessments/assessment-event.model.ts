export type EventStatus = 'draft' | 'scheduled' | 'in_progress' | 'assessed' | 'under_review' | 'approved' | 'declined' | 'postponed' | 'completed' | 'cancelled' | 'requested';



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
  assessment_types: string[];
  assessment_date: string;
  status: EventStatus;
  related_assessments?: string;
  scheduled_by: string;
  scheduled_date: string;
  status_comment?: string;
  participants: Participant[];
}