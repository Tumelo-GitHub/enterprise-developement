import { Injectable } from '@angular/core';
import { Observable, of } from 'rxjs';
import { AssessmentEvent } from '../assessment-event.model';

@Injectable({ providedIn: 'root' })
export class AssessmentEventService {
  readonly smmes = [
    { id: 1, name: 'Sample Bakery' },
    { id: 2, name: 'Sample Traders' },
  ];
  readonly programmes = ['Enterprise Support', 'Programme B'];
  readonly assessmentTypes = ['Baseline Diagnostic', 'Mid-Term Growth Review', 'Financial & Tax Readiness', 'Exit & Graduation Audit'];
  readonly bdspStaff = ['Employee A', 'Employee B', 'Employee C'];

  private events: AssessmentEvent[] = [{
    id: 1, smme: 1, smmeName: 'Sample Bakery', programme: 'Enterprise Support',
    assessment_types: ['Baseline Diagnostic'], assessment_date: '2027-01-15', status: 'scheduled',
    scheduled_by: 'Test User', scheduled_date: '2026-12-22',
    participants: [
      { type: 'bdsp', name: 'Employee A', role: '' },
      { type: 'smme', name: 'Sam Sample', role: 'Owner' },
    ],
  }];

  getAll(): Observable<AssessmentEvent[]> {
    return of([...this.events]);
  }

  get(id: number): Observable<AssessmentEvent | undefined> {
    return of(this.events.find(e => e.id === id));
  }

  create(data: Omit<AssessmentEvent, 'id' | 'smmeName'>): Observable<AssessmentEvent> {
    const event = { ...data, id: Date.now(), smmeName: this.nameOf(data.smme) };
    this.events.push(event);
    return of(event);
  }

  update(id: number, changes: Partial<AssessmentEvent>): Observable<AssessmentEvent> {
    const i = this.events.findIndex(e => e.id === id);
    const merged = { ...this.events[i], ...changes };
    this.events[i] = { ...merged, smmeName: this.nameOf(merged.smme) };
    return of(this.events[i]);
  }

  private nameOf(id: number): string {
    return this.smmes.find(s => s.id === id)?.name ?? 'Unknown';
  }
}