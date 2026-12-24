import { Component, OnInit, inject } from '@angular/core';
import { Router } from '@angular/router';
import { PageEvent } from '@angular/material/paginator';
import { AssessmentEvent, EventStatus, Participant } from '../assessment-event.model';
import { AssessmentEventService } from '../services/assessment-event.service';

interface Day {
  key: string;
  number: number;
  inMonth: boolean;
  isToday: boolean;
  events: AssessmentEvent[];
}

const toKey = (d: Date) => d.toLocaleDateString('en-CA'); // yyyy-MM-dd, local time

@Component({
  selector: 'app-event-list',
  standalone: false,
  templateUrl: './event-list.component.html',
  styleUrls: ['./event-list.component.scss'],
})
export class EventListComponent implements OnInit {
  private router = inject(Router);
  private service = inject(AssessmentEventService);

  events: AssessmentEvent[] = [];
  filtered: AssessmentEvent[] = [];
  paged: AssessmentEvent[] = [];
  days: Day[] = [];
  loading = true;
  failed = false;

  view: 'list' | 'calendar' = 'list';
  term = '';
  status: EventStatus | '' = '';
  programme = '';
  showFilters = false;
  statuses = Object.values(EventStatus);
  programmes: string[] = [];

  pageIndex = 0;
  pageSize = 10;
  month = new Date(new Date().getFullYear(), new Date().getMonth(), 1);
  weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  ngOnInit(): void {
    this.service.getAll().subscribe({
      next: events => {
        this.events = events;
        this.programmes = [...new Set(events.map(e => e.programme?.name).filter(Boolean))].sort();
        this.loading = false;
        this.apply();
      },
      error: () => {
        this.loading = false;
        this.failed = true;
      },
    });
    this.buildCalendar();
  }

  /** Runs search and filters; both views read the result. */
  apply(): void {
    const term = this.term.trim().toLowerCase();
    this.filtered = this.events.filter(e =>
      (!this.status || e.status === this.status) &&
      (!this.programme || e.programme?.name === this.programme) &&
      `${e.smme?.name} ${e.programme?.name} ${e.status} ${e.scheduled_by ?? ''}`.toLowerCase().includes(term));
    this.pageIndex = 0;
    this.updatePage();
    this.buildCalendar();
  }

  clear(): void {
    this.term = this.programme = '';
    this.status = '';
    this.apply();
  }

  onPage(e: PageEvent): void {
    this.pageIndex = e.pageIndex;
    this.pageSize = e.pageSize;
    this.updatePage();
  }

  private updatePage(): void {
    const start = this.pageIndex * this.pageSize;
    this.paged = this.filtered.slice(start, start + this.pageSize);
  }

  shiftMonth(step: number): void {
    this.month = new Date(this.month.getFullYear(), this.month.getMonth() + step, 1);
    this.buildCalendar();
  }

  today(): void {
    this.month = new Date(new Date().getFullYear(), new Date().getMonth(), 1);
    this.buildCalendar();
  }

  private buildCalendar(): void {
    const year = this.month.getFullYear();
    const month = this.month.getMonth();
    const offset = (this.month.getDay() + 6) % 7; // Monday first
    const length = new Date(year, month + 1, 0).getDate();
    const cells = Math.ceil((offset + length) / 7) * 7;
    const todayKey = toKey(new Date());

    this.days = Array.from({ length: cells }, (_, i) => {
      const date = new Date(year, month, i - offset + 1);
      const key = toKey(date);
      return {
        key,
        number: date.getDate(),
        inMonth: date.getMonth() === month,
        isToday: key === todayKey,
        events: this.filtered.filter(e => e.assessment_date?.slice(0, 10) === key),
      };
    });
  }

  initials(p: Participant): string {
    return (p.name ?? '').split(' ').filter(Boolean).slice(0, 2).map(w => w[0]).join('').toUpperCase();
  }

  create(): void {
    this.router.navigate(['/assessments/events/new']);
  }

  open(id: number): void {
    this.router.navigate(['/assessments/events', id]);
  }

  edit(id: number): void {
    this.router.navigate(['/assessments/events', id, 'edit']);
  }
}