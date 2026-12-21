import { Component, OnInit, inject } from '@angular/core';
import { FormArray, FormBuilder, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { EventStatus, Participant } from '../assessment-event.model';
import { AssessmentEventService } from '../services/assessment-event.service';

@Component({
  selector: 'app-event-form',
  standalone: false,
  templateUrl: './event-form.component.html',
  styleUrls: ['./event-form.component.scss'],
})
export class EventFormComponent implements OnInit {
  private fb = inject(FormBuilder);
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private service = inject(AssessmentEventService);

  id = 0;
  saving = false;
  smmes = this.service.smmes;
  statuses: EventStatus[] = ['requested', 'scheduled', 'completed', 'postponed', 'cancelled'];

  form = this.fb.nonNullable.group({
    smme: this.fb.control<number | null>(null, Validators.required),
    programme: ['', Validators.required],
    assessment_date: ['', Validators.required],
    status: this.fb.nonNullable.control<EventStatus>('scheduled'),
    related_assessments: [''],
    participants: this.fb.array<any>([]),
  });

  get participants(): FormArray {
    return this.form.controls.participants;
  }

  ngOnInit(): void {
    this.id = Number(this.route.snapshot.paramMap.get('id'));
    if (!this.id) return;
    this.service.get(this.id).subscribe(event => {
      if (!event) return;
      event.participants.forEach(p => this.addParticipant(p));
      this.form.patchValue(event);
    });
  }

  addParticipant(p: Participant = { type: 'bdsp', name: '', role: '' }): void {
    this.participants.push(this.fb.nonNullable.group({ ...p }));
  }

  removeParticipant(i: number): void {
    this.participants.removeAt(i);
  }

  submit(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }
    this.saving = true;
    const value = this.form.getRawValue();
    const data = { ...value, smme: value.smme!, participants: value.participants as Participant[] };
    const request = this.id ? this.service.update(this.id, data) : this.service.create(data);
    request.subscribe(() => this.cancel());
  }

  cancel(): void {
    this.router.navigate(['/assessments/events']);
  }
}