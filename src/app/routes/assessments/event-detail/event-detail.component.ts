import { Component, OnInit, inject } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
import { AssessmentEvent, EventStatus, Participant } from '../assessment-event.model';
import { AssessmentEventService } from '../services/assessment-event.service';

interface Stage {
  label: string;
  note: string;
  icon: string;
  state: 'done' | 'current' | 'pending';
}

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
  stages: Stage[] = [];
  groups: { title: string; people: Participant[] }[] = [];
  assessor = '';

  statuses: EventStatus[] = Object.values(EventStatus);
  newStatus?: EventStatus;
  scheduledBy = '';
  error = '';

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    this.service.get(id).subscribe({
      next: event => {
        if (event) this.show(event);
        this.loading = false;
      },
      error: () => (this.loading = false),
    });
  }

  private show(event: AssessmentEvent): void {
    this.event = event;
    const people = event.participants ?? [];
    this.groups = [
      { type: 'smme', title: `${event.smme.name} (SMME)` },
      { type: 'bdsp', title: 'BDSP' },
      { type: 'other', title: 'Other participants' },
    ]
      .map(g => ({ title: g.title, people: people.filter(p => p.type === g.type) }))
      .filter(g => g.people.length);
    this.assessor = people.filter(p => p.type === 'bdsp').map(p => p.name).join(', ');

    const completed = event.status === EventStatus.Completed;
    const scheduled = completed || event.status === EventStatus.Scheduled;
    this.stages = [
      { label: 'Scheduled', icon: 'event_available', state: scheduled ? 'done' : 'pending',
        note: scheduled ? 'Date confirmed' : event.status },
      { label: 'Assessed', icon: 'assignment', state: completed ? 'done' : scheduled ? 'current' : 'pending',
        note: completed ? 'Completed' : 'Not completed' },
      // The API has no review or approval data yet, so these stay pending.
      { label: 'Under review', icon: 'rate_review', state: 'pending', note: 'Pending submission' },
      { label: 'Approved', icon: 'verified', state: 'pending', note: 'Awaiting outcome' },
    ];
  }

  initials(name: string): string {
    return (name ?? '').split(' ').filter(Boolean).slice(0, 2).map(w => w[0]).join('').toUpperCase();
  }

  back(): void {
    this.router.navigate(['/assessments/events']);
  }

  edit(): void {
    this.router.navigate(['/assessments/events', this.event!.id, 'edit']);
  }

  saveStatus(): void {
    if (!this.newStatus) return;
    this.error = '';
    this.service.updateStatus(this.event!.id, this.newStatus, this.scheduledBy.trim()).subscribe({
      next: event => {
        this.show(event);
        this.newStatus = undefined;
        this.scheduledBy = '';
      },
      error: err => {
        this.error = 'The status was not saved. Try again.';
        console.error(err.status, err.error);
      },
    });
  }

  startAssessment(): void {
    this.router.navigate(['/assessments/business'], { queryParams: { event: this.event!.id } });
  }
}