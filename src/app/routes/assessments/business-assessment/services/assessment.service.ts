import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable, of, throwError, tap } from 'rxjs';
import { delay, map, take } from 'rxjs/operators';
import { AssessmentEvent } from '../../assessment-event/assessment-event.model';
import { AssessmentEventService } from '../../assessment-event/services/assessment-event.service';
import { SECTIONS } from '../config/questionnaire.config';
import {
  AssessmentStatus, IApiResponse, IAssessment, ISaveSection, ISection, ISectionSummary
} from '../models/assessment.model';

interface MockState { status: AssessmentStatus; started_at: string | null; ended_at: string | null; }

@Injectable({ providedIn: 'root' })
export class AssessmentService {
  private http = inject(HttpClient);
  private events = inject(AssessmentEventService);

  private readonly useMock: boolean = true;
  private readonly url = 'api/assessment/assessment';
  private readonly mockSections = new Map<string, ISection>();
  private readonly mockStates = new Map<number, MockState>();
  private readonly mockNames = new Map<number, string>();

  createAssessment(event_id: number): Observable<IApiResponse<IAssessment>>{
    return this.http.post<IApiResponse<IAssessment>>(this.url, {event_id: event_id});
  }

  getAssessments(): Observable<IApiResponse<IAssessment[]>> {
    return this.http.get<IApiResponse<IAssessment[]>>(this.url, { params: { per_page: 100 } }).pipe(tap(res =>console.log(res)));
  }

  getAssessment(id: number): Observable<IApiResponse<IAssessment>> {
    return this.http.get<IApiResponse<IAssessment>>(`${this.url}/${id}`).pipe(
      tap(res => console.log(res))
    );
  }

  updateStatus(id: number, status: AssessmentStatus): Observable<IApiResponse<IAssessment>> {
    if (!this.useMock) {
      return this.http.post<IApiResponse<IAssessment>>(`${this.url}/${id}/status`, { status });
    }
    if (status === 'Completed' && this.mockCompleted(id) < SECTIONS.length) {
      return throwError(() => ({ error: { message: 'Complete every section before completing the assessment.' } }));
    }
    this.setMockStatus(id, status);
    return this.findMock(id);
  }

  getSections(id: number): Observable<IApiResponse<ISectionSummary[]>> {
    if (!this.useMock) {
      return this.http.get<IApiResponse<ISectionSummary[]>>(`${this.url}/${id}/sections`);
    }
    return this.reply(SECTIONS.map(s => {
      const { key, number, title, is_complete } = this.mockSection(id, s.key);
      return { key, number, title, is_complete };
    }));
  }

  getSection(id: number, key: string): Observable<IApiResponse<ISection>> {
    return this.useMock
      ? this.reply(this.mockSection(id, key))
      : this.http.get<IApiResponse<ISection>>(`${this.url}/${id}/sections/${key}`);
  }

  saveSection(id: number, key: string, body: ISaveSection): Observable<IApiResponse<ISection>> {
    if (!this.useMock) {
      return this.http.put<IApiResponse<ISection>>(`${this.url}/${id}/sections/${key}`, body);
    }
    const current = this.mockSection(id, key);
    if (current.version !== body.version) {
      return throwError(() => ({ error: { message: 'Someone else changed this section. Reload before saving.' } }));
    }
    const saved: ISection = {
      ...current, data: body.data, is_complete: body.mark_complete, version: current.version + 1
    };
    this.mockSections.set(`${id}/${key}`, saved);
    if (this.mockState(id).status === 'Draft') { this.setMockStatus(id, 'InProgress'); }
    return this.reply(saved);
  }

  // ---- Mock data: lost on refresh. Uses the event id as the assessment id. ----

  private reply<T>(data: T): Observable<IApiResponse<T>> {
    return of({ data: JSON.parse(JSON.stringify(data)) as T }).pipe(delay(200));
  }

  private findMock(id: number): Observable<IApiResponse<IAssessment>> {
    return this.events.getAll().pipe(take(1), map(list => {
      const event = list.find(e => Number(e.id) === id);
      if (!event) { throw { error: { message: 'This assessment could not be found.' } }; }
      return { data: this.mockAssessment(event) };
    }));
  }

  private mockState(id: number): MockState {
    return this.mockStates.get(id) ?? { status: 'Draft', started_at: null, ended_at: null };
  }

  private setMockStatus(id: number, status: AssessmentStatus): void {
    const now = new Date().toISOString();
    this.mockStates.set(id, {
      status,
      started_at: status === 'Draft' ? null : this.mockState(id).started_at ?? now,
      ended_at: status === 'Completed' ? now : null
    });
  }

  private mockCompleted(id: number): number {
    return SECTIONS.filter(s => this.mockSection(id, s.key).is_complete).length;
  }

  private mockSection(id: number, key: string): ISection {
    const index = SECTIONS.findIndex(s => s.key === key);
    return this.mockSections.get(`${id}/${key}`) ?? {
      key,
      number: index + 1,
      title: SECTIONS[index].title,
      is_complete: false,
      version: 1,
      data: key === 'business_details' ? { business_name: this.mockNames.get(id) ?? null } : {}
    };
  }

  private mockAssessment(event: AssessmentEvent): IAssessment {
    const id = Number(event.id);
    const total = SECTIONS.length;
    const completed = this.mockCompleted(id);
    this.mockNames.set(id, event.smme.name);
    return {
      id,
      event_id: id,
      smme: { id: Number(event.smme.id), name: event.smme.name },
      type: { id: 1, name: 'Business Assessment' },
      category: null,
      assessor: { id: 0, name: 'Not assigned yet' },
      ...this.mockState(id),
      score: null,
      date: String(event.assessment_date ?? ''),
      summary: null,
      notes: null,
      checks: { completed: 0, total: 0, percent: 0 },
      section_progress: { completed, total, percent: Math.round((completed / total) * 100) },
      scorecard: []
    };
  }
}