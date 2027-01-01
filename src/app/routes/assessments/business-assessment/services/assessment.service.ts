import { HttpClient } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import {
  AssessmentStatus, IApiResponse, IAssessment, ISaveSection, ISection, ISectionSummary
} from '../models/assessment.model';

interface MockState { status: AssessmentStatus; started_at: string | null; ended_at: string | null; }

@Injectable({ providedIn: 'root' })
export class AssessmentService {
  private http = inject(HttpClient);
  private readonly url = 'api/assessment/assessment';

  createAssessment(event_id: number): Observable<IApiResponse<IAssessment>> {
    return this.http.post<IApiResponse<IAssessment>>(this.url, { event_id: event_id })
  }

  getAssessments(): Observable<IApiResponse<IAssessment[]>> {
    return this.http.get<IApiResponse<IAssessment[]>>(this.url, { params: { per_page: 100 } });
  }

  getAssessment(id: number): Observable<IApiResponse<IAssessment>> {
    return this.http.get<IApiResponse<IAssessment>>(`${this.url}/${id}`);
  }

  updateStatus(id: number, status: AssessmentStatus): Observable<IApiResponse<IAssessment>> {
    return this.http.post<IApiResponse<IAssessment>>(`${this.url}/${id}/status`, { status });
  }

  getSections(id: number): Observable<IApiResponse<ISectionSummary[]>> {
    return this.http.get<IApiResponse<ISectionSummary[]>>(`${this.url}/${id}/sections`);
  }

  getSection(id: number, key: string): Observable<IApiResponse<ISection>> {
    return this.http.get<IApiResponse<ISection>>(`${this.url}/${id}/sections/${key}`);
  }

  saveSection(id: number, key: string, body: ISaveSection): Observable<IApiResponse<ISection>> {
    return this.http.put<IApiResponse<ISection>>(`${this.url}/${id}/sections/${key}`, body);
  }

}