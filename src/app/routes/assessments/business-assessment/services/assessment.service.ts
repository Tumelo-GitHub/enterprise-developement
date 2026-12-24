import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable, of, throwError } from 'rxjs';
import { delay } from 'rxjs/operators';
import { SECTIONS } from '../config/questionnaire.config';
import { IApiResponse, IAssessment, ISaveSection, ISection, ISectionSummary } from '../models/assessment.model';

@Injectable({ providedIn: 'root' })
export class AssessmentService {
  private readonly useMock: boolean = true;
  private readonly url = 'api/assessment/assessments';
  private readonly mockStore = new Map<string, ISection>();

  constructor(private http: HttpClient) { }

  getAssessment(id: number): Observable<IApiResponse<IAssessment>> {
    return this.useMock
      ? this.reply(this.mockAssessment(id))
      : this.http.get<IApiResponse<IAssessment>>(`${this.url}/${id}`);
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
      ...current,
      data: body.data,
      is_complete: body.mark_complete,
      version: current.version + 1
    };
    this.mockStore.set(`${id}/${key}`, saved);
    return this.reply(saved);
  }

  // ---- Mock data: lost when the page is refreshed ----

  private reply<T>(data: T): Observable<IApiResponse<T>> {
    return of({ data: JSON.parse(JSON.stringify(data)) as T }).pipe(delay(200));
  }

  private mockSection(id: number, key: string): ISection {
    const storeKey = `${id}/${key}`;
    let section = this.mockStore.get(storeKey);
    if (!section) {
      const index = SECTIONS.findIndex(s => s.key === key);
      section = {
        key,
        number: index + 1,
        title: SECTIONS[index].title,
        is_complete: false,
        version: 1,
        data: key === 'business_details' ? {
          business_name: 'Kgomotso Logistics (Pty) Ltd',
          trading_name: 'Kgomotso Logistics',
          business_sector: 'Freight & Supply Chain Logistics',
          registration_number: '2019/418290/07',
          business_owners: ['Kgomotso Mokoena', 'Sipho Sithole'],
          operations_start_month: '2019-03',
          bbbee_level: '1',
          enterprise_size: 'eme',
          black_ownership_pct: 100,
          black_women_ownership_pct: 51,
          youth_ownership_pct: 40
        } : {}
      };
      this.mockStore.set(storeKey, section);
    }
    return section;
  }

  private mockAssessment(id: number): IAssessment {
    const total = SECTIONS.length;
    const completed = SECTIONS.filter(s => this.mockSection(id, s.key).is_complete).length;
    return {
      id,
      event_id: 1,
      smme: { id: 1, name: 'Kgomotso Logistics' },
      type: { id: 1, name: 'Business Assessment' },
      category: { id: 1, name: 'Tender Readiness' },
      assessor: { id: 1, name: 'Thabo Mokoena' },
      status: 'InProgress',
      score: null,
      date: '2026-12-20',
      started_at: '2026-12-20T09:15:00+02:00',
      ended_at: null,
      summary: null,
      notes: null,
      checks: { completed: 0, total: 0, percent: 0 },
      section_progress: { completed, total, percent: Math.round((completed / total) * 100) },
      scorecard: []
    };
  }
}