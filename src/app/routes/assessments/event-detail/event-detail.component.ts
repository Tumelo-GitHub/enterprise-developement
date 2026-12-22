import { Component, OnInit, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AssessmentEvent, EventStatus } from '../assessment-event.model';
import { AssessmentEventService } from '../services/assessment-event.service';

@Component({
  selector: 'app-event-detail',
  standalone: false,
  templateUrl: './event-detail.component.html',
  styleUrls: ['./event-detail.component.scss'],
})
export class EventDetailComponent implements OnInit {
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private service = inject(AssessmentEventService);

  event?: AssessmentEvent;
  loading = true;

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    this.service.get(id).subscribe(event => {
      this.event = event;
      this.loading = false;
    });
  }

  back(): void {
    this.router.navigate(['/assessments/events']);
  }

  edit(): void {
    this.router.navigate(['/assessments/events', this.event!.id, 'edit']);
  }

  statuses: EventStatus[] = ['draft', 'scheduled', 'in_progress', 'assessed', 'under_review', 'approved', 'declined'];
  newStatus?: EventStatus;

  saveStatus(): void {
    this.service.update(this.event!.id, { status: this.newStatus! }).subscribe(event => {
      this.event = event;
      this.newStatus = undefined;
    });
  }

  startAssessment(): void {
    this.router.navigate(['/assessments/business'], {
      queryParams: { event: this.event!.id },
    });
  }
}