import { Component, OnInit, inject } from '@angular/core';
import { Router } from '@angular/router';
import { AssessmentEvent } from '../assessment-event.model';
import { AssessmentEventService } from '../services/assessment-event.service';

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

  ngOnInit(): void {
    this.service.getAll().subscribe(events => (this.events = events));
  }

  create(): void {
    this.router.navigate(['/assessments/events/new']);
  }

  open(id: number): void {
    this.router.navigate(['/assessments/events', id]);
  }
}