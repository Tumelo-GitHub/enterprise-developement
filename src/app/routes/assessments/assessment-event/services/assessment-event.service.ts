import { Injectable, inject } from '@angular/core';
import { Observable} from 'rxjs';
import { AssessmentEvent, EventStatus, Participant } from '../assessment-event.model';
import { HttpClient} from '@angular/common/http';
import { map, switchMap } from 'rxjs/operators';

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


  getAll(): Observable<AssessmentEvent[]> {
    return this.http
      .get<{ data: AssessmentEvent[] }>(this.api)
      .pipe(map(res => res.data));
  }

  get(id: number): Observable<AssessmentEvent | undefined> {
  return this.getAll().pipe(map(events => events.find(e => Number(e.id) === Number(id))));
}

  create(data: any): Observable<AssessmentEvent> {
    const { participants, ...rest } = data;
    const type = (type: Participant['type']) => participants.filter((p: Participant) => p.type === type);

    const payload = {
      ...rest,
      bdsp_participant: type('bdsp').map((p: Participant) => p.id),
      smme_participant: type('smme').map((p: Participant) => p.id),
      generic_participant: type('other').map((p: Participant) => ({ full_name: p.name, role: p.role }))
    }

    return this.http.post<AssessmentEvent>(this.api, payload);
  }

  update(id: number, changes: any): Observable<AssessmentEvent> {
    const fields = {
      smme: changes.smme,
      programme: changes.programme,
      assessment_date: changes.assessment_date?.slice(0, 10),
      status: changes.status ? toApiStatus(changes.status) : undefined,
      scheduled_by: changes.scheduled_by,
      scheduled_date: changes.scheduled_date?.slice(0, 10),
    };

    const body = Object.fromEntries(Object.entries(fields).filter(([, value]) => !!value));

    return this.http
      .post<{ data: ApiEvent }>(`${this.api}/${id}`, body)
      .pipe(switchMap(() => this.get(id)), map(e => e!));
  }

  updateStatus(id: number, status: EventStatus, scheduledBy?: string): Observable<AssessmentEvent> {
    const body = {
      status: status.charAt(0).toUpperCase() + status.slice(1),
      ...(scheduledBy ? { scheduled_by: scheduledBy } : {}),
    };
    return this.http
      .post<{ data: ApiEvent }>(`${this.api}/${id}/status`, body)
      .pipe(switchMap(() => this.get(id)), map(e => e!));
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

  getBdspStaff() {
     return this.http.get<{ data: { id: string; name: string }[] }>('api/bdsp/employees').pipe(
      map(res => res.data.map(b => ({ id: Number(b.id), name: b.name }))),
    );
  }

}