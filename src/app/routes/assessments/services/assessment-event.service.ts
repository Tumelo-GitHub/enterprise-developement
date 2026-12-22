import { Injectable, inject } from '@angular/core';
import { Observable, forkJoin, of, scheduled, throwError } from 'rxjs';
import { AssessmentEvent, EventStatus, Participant } from '../assessment-event.model';
import { HttpClient, HttpErrorResponse } from '@angular/common/http';
import { catchError, map, switchMap } from 'rxjs/operators';

interface ApiEvent {
  id: string;
  smme: string;
  programme: string;
  assessment_date: string;
  status: string;
  scheduled_by: string | null;
  scheduled_date: string | null;
  participants?: Participant[];
}

const toApiStatus = (status: EventStatus) => status.charAt(0).toUpperCase() + status.slice(1);

@Injectable({ providedIn: 'root' })
export class AssessmentEventService {
  private http = inject(HttpClient);
  private readonly api = 'api/assessment/events';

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
    return this.http.get<{ data: ApiEvent }>(`${this.api}/${id}`).pipe(
      switchMap(res => this.toEvent(res.data)),
      catchError((error: HttpErrorResponse) => (error.status === 404 ? of(undefined): throwError(() => error))),
    );
  }

  create(data: Omit<AssessmentEvent, 'id' | 'smmeName'>): Observable<AssessmentEvent> {
    const event = { ...data, id: Date.now(), smmeName: this.nameOf(data.smme) };
    this.events.push(event);
    return of(event);
  }

  update(id: number, changes: Partial<AssessmentEvent>): Observable<AssessmentEvent> {
    const fields = {
      smme: changes.smme,
      programme: changes.programmeId,
      assessment_date: changes.assessment_date,
      status: changes.status ? toApiStatus(changes.status) : undefined,
      scheduled_by: changes.scheduled_by,
      scheduled_date: changes.scheduled_date,
    };

    const body = Object.fromEntries(Object.entries(fields).filter(([, value]) => !!value));

    return this.http
      .post<{ data: ApiEvent }>(`${this.api}/${id}`, body)
      .pipe(switchMap(res => this.toEvent(res.data)));
  }

  updateStatus(id: number, status: EventStatus, scheduledBy?: string): Observable<AssessmentEvent> {
    const body = {
      status: status.charAt(0).toUpperCase() + status.slice(1),
      ...(scheduledBy ? { scheduled_by: scheduledBy } : {}),
    };
    return this.http
      .post<{ data: ApiEvent }>(`${this.api}/${id}/status`, body)
      .pipe(switchMap(res => this.toEvent(res.data)));
  }

  private toEvent(row: ApiEvent): Observable<AssessmentEvent> {
    const name = (url: string, field: string, fallback: string) =>
      this.http.get<{ data: Record<string, string> }>(url).pipe(
        map(res => res.data?.[field] || fallback),
        catchError(() => of(fallback)),
      );

      return forkJoin({
        smmeName: name(`api/smme/${row.smme}`, 'smme_name', `SMME #${row.smme}`),
        programme: name(`api/programme/${row.programme}`, 'programme_name', `Programme #${row.programme}`),
      }).pipe(
        map(names => ({
        ...names,
        id: Number(row.id),
        smme: Number(row.smme),
        programmeId: Number(row.programme),
        assessment_date: row.assessment_date.slice(0, 10),
        status: row.status.toLowerCase() as EventStatus,
        scheduled_by: row.scheduled_by ?? '',
        scheduled_date: row.scheduled_date?.slice(0, 10) ?? '',
        participants: row.participants ?? [],
        // Not returned by the API
        assessment_types: [],
      })),
      );
  }

  private nameOf(id: number): string {
    return this.smmes.find(s => s.id === id)?.name ?? 'Unknown';
  }

  getProgrammes() {
    return this.http.get<{ data: { id: string; programme_name: string }[] }>('api/programme').pipe(
      map(res => res.data.map(p => ({ id: Number(p.id), name: p.programme_name }))),
    );
  }

  getSmmes() {
    return this.http.get<{ data: { id: string; smme_name: string }[] }>('api/smme').pipe(
      map(res => res.data.map(s => ({ id: Number(s.id), name: s.smme_name }))),
    );
  }
}