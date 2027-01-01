import { Component, OnInit, inject } from '@angular/core';
import { combineLatest } from 'rxjs';
import { AssessmentEvent } from '../assessment-event/assessment-event.model';
import { AssessmentEventService } from '../assessment-event/services/assessment-event.service';
import { AssessmentStatus, IAssessment, STATUS_LABELS } from './models/assessment.model';
import { AssessmentService } from './services/assessment.service';
import { Router } from '@angular/router';

interface Row {
  event: AssessmentEvent;
  assessment?: IAssessment;
}

// Only events with these statuses appear on the dashboard
const VISIBLE = ['scheduled', 'inprogress', 'completed'];

@Component({
  selector: 'app-business-assessment',
  standalone: false,
  template: `
    <div class="nw-stack business-page">
      <app-page-header
        title="Business Assessments"
        subtitle="Businesses with a scheduled assessment"
      ></app-page-header>
      <p class="error" *ngIf="error" role="alert">{{ error }}</p>
  
      <div class="panel panel-body">
        <div class="status-line">
          <input
            class="nw-input"
            [(ngModel)]="search"
            aria-label="Search businesses"
            placeholder="Search by business name"
          />
          <select class="nw-input" [(ngModel)]="filter" aria-label="Filter by status">
            <option value="">All ({{ rows.length }})</option>
            <option *ngFor="let s of statuses" [value]="s">{{ labels[s] }} ({{ count(s) }})</option>
          </select>
        </div>

        <p class="nw-muted" *ngIf="loading">Loading...</p>
        <p class="nw-muted" *ngIf="!loading && !error && !filtered.length">No assessments to show.</p>

        <div class="nw-table-wrap" *ngIf="filtered.length">
          <table class="nw-table">
            <thead>
              <tr>
                <th>Business</th>
                <th>Assessment date</th>
                <th>Status</th>
                <th>Progress</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              <tr *ngFor="let row of filtered">
                <td><strong>{{ row.event.smme.name }}</strong></td>
                <td>{{ row.event.assessment_date | date: 'dd MMM yyyy' }}</td>
                <td>
                  <span class="badge" [attr.data-status]="status(row)">{{ labels[status(row)] }}</span>
                </td>
                <td>
                  <span class="nw-small">{{ percent(row) }}%</span>
                  <progress class="bar" [value]="percent(row)" max="100" aria-label="Progress"></progress>
                </td>
                <td>
                  <button
                    type="button"
                    class="nw-btn-primary"
                    (click)="start(row)"
                  >
                    {{ action(row) }}
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  `,
})
export class BusinessAssessmentComponent implements OnInit {
  private events = inject(AssessmentEventService);
  private assessments = inject(AssessmentService);
  private router = inject(Router);

  labels = STATUS_LABELS;
  statuses: AssessmentStatus[] = ['Draft', 'InProgress', 'Completed'];
  rows: Row[] = [];
  search = '';
  filter: AssessmentStatus | '' = '';
  loading = true;
  error = '';

  ngOnInit(): void {
    combineLatest([this.events.getAll(), this.assessments.getAssessments()]).subscribe({
      next: ([events, assessments]) => {
        this.rows = events
          .filter((e) => VISIBLE.includes(String(e.status).toLowerCase().replace(/[^a-z]/g, '')))
          .map((event) => ({
            event,
            assessment: assessments.data.find((a) => a.event_id === Number(event.id)),
          }));
        this.loading = false;
      },
      error: () => {
        this.loading = false;
        this.error = 'Could not load the assessments. Please try again.';
      },
    });
  }

  get filtered(): Row[] {
    const term = this.search.trim().toLowerCase();
    return this.rows.filter(
      (r) => r.event.smme.name.toLowerCase().includes(term) && (!this.filter || this.status(r) === this.filter),
    );
  }

  count(status: AssessmentStatus): number {
    return this.rows.filter((r) => this.status(r) === status).length;
  }

  status(row: Row): AssessmentStatus {
    return row.assessment?.status ?? 'Draft';
  }

  percent(row: Row): number {
    return row.assessment?.section_progress.percent ?? 0;
  }

  action(row: Row): string {
    const status = this.status(row);
    if (status === 'Draft') {
      return 'Start Assessment';
    }
    return status === 'Completed' ? 'View Assessment' : 'Continue Assessment';
  }

  start(row: Row): void {
    if(row.assessment){
      this.router.navigate(['/assessments/business', row.assessment.id]);
      return;
    }

    this.assessments.createAssessment(Number(row.event.id)).subscribe({
      next: ({data})=> this.router.navigate(['/assessments/business', data.id]),
      error: () => (this.error = 'Could not start the assessment. Please try again.')
    });
  }
}