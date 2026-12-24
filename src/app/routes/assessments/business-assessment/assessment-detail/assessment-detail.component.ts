import { Component, OnInit, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AssessmentStatus, IAssessment, ISectionSummary, STATUS_LABELS } from '../models/assessment.model';
import { AssessmentService } from '../services/assessment.service';

@Component({
  selector: 'app-assessment-detail',
  standalone: false,
  templateUrl: './assessment-detail.component.html',
})
export class AssessmentDetailComponent implements OnInit {
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private service = inject(AssessmentService);

  labels = STATUS_LABELS;
  statuses: AssessmentStatus[] = ['Draft', 'InProgress', 'Completed'];
  assessment?: IAssessment;
  sections: ISectionSummary[] = [];
  editing = false;
  busy = false;
  error = '';

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    this.service.getAssessment(id).subscribe({
      next: ({ data }) => (this.assessment = data),
      error: (err) => this.fail(err),
    });
    this.service.getSections(id).subscribe({
      next: ({ data }) => (this.sections = data),
      error: (err) => this.fail(err),
    });
  }

  changeStatus(status: string): void {
    this.setStatus(status as AssessmentStatus, () => (this.editing = false));
  }

  /** Opens the chosen section, or the first unfinished one */
  openQuestionnaire(key?: string): void {
    if (!this.assessment) {
      return;
    }
    const section = key ?? this.sections.find((s) => !s.is_complete)?.key;
    const go = () =>
      this.router.navigate(['/assessments/business', this.assessment!.id, 'questionnaire'], {
        queryParams: { section },
      });
    if (this.assessment.status === 'Draft') {
      this.setStatus('InProgress', go);
    } else {
      go();
    }
  }

  private setStatus(status: AssessmentStatus, done: () => void): void {
    if (!this.assessment || this.busy) {
      return;
    }
    this.busy = true;
    this.error = '';
    this.service.updateStatus(this.assessment.id, status).subscribe({
      next: ({ data }) => {
        this.assessment = data;
        this.busy = false;
        done();
      },
      error: (err) => this.fail(err),
    });
  }

  private fail(err: any): void {
    this.busy = false;
    this.error = err?.error?.message ?? 'Something went wrong. Please try again.';
  }
}
