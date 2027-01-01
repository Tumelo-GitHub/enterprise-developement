import { Component, OnInit, inject } from '@angular/core';
import { FormArray, FormBuilder, FormControl, Validators } from '@angular/forms';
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

  step = 1;
  showError = false;

  smmes: { id: number; name: string }[] = [];
  programmes: { id: number; name: string }[] = [];
  bdsp_staff: { id: number; name: string }[] = [];
  statuses: EventStatus[] = Object.values(EventStatus)
  groups = [
    { type: 'smme' as const, title: 'SMME participants' },
    { type: 'other' as const, title: 'Generic participants' },
  ];

  form = this.fb.nonNullable.group({
    smme: this.fb.control<number | null>(null, Validators.required),
    programme: this.fb.control<number | null>(null, Validators.required),
    assessment_date: ['', Validators.required],
    related_assessments: this.fb.nonNullable.control<number[]>([]),
    status: this.fb.nonNullable.control<EventStatus>(EventStatus.Scheduled),
    scheduled_by: ['', Validators.required],
    scheduled_date: [new Date().toLocaleDateString('en-CA'), Validators.required],
    status_comment: [''],
    bdsp: this.fb.nonNullable.control<number[]>([], Validators.required),
    participants: this.fb.array<any>([]),
  });

  get participants(): FormArray {
    return this.form.controls.participants;
  }

  ngOnInit(): void {
    this.service.getProgrammes().subscribe(list => (this.programmes = list));
    this.service.getSmmes().subscribe(list => (this.smmes = list));
    this.service.getBdspStaff().subscribe(list => (this.bdsp_staff = list));

    this.form.controls.status.valueChanges.subscribe(status => {
      const { scheduled_by, scheduled_date } = this.form.controls;
      for (const control of [scheduled_by, scheduled_date]) {
        status === EventStatus.Scheduled ? control.enable() : control.disable();
      }
    });

    this.id = Number(this.route.snapshot.paramMap.get('id'));

    if (!this.id) return;

    this.form.controls.bdsp.clearValidators();
    this.form.controls.bdsp.updateValueAndValidity();

    this.service.get(this.id).subscribe(event => {
      if (!event) return;
      if (!this.statuses.includes(event.status)) this.statuses = [...this.statuses, event.status];

      const { participants, ...details } = event;
      participants.filter(p => p.type !== 'bdsp').forEach(p => this.addParticipant(p));
      this.form.patchValue({
        ...details,
        assessment_date: details.assessment_date.slice(0, 10),
        smme: details.smme.id,
        programme: details.programme.id,
        bdsp: participants.filter(p => p.type === 'bdsp').map(p => p.id!),
      });
    });
  }

  next(): void {
    const c = this.form.controls;
    const fields = [c.smme, c.programme, c.assessment_date, c.status, c.scheduled_by, c.scheduled_date];
    this.showError = fields.some(f => f.invalid);
    if (!this.showError) this.step = 2;
  }

  previous(): void {
    this.showError = false;
    this.step = 1;
  }

  addParticipant(p: Participant): void {
    this.participants.push(this.fb.nonNullable.group({ ...p }));
  }

  removeParticipant(i: number): void {
    this.participants.removeAt(i);
  }

  toggle(field:  'bdsp', value: string | number): void {
    const control = this.form.controls[field] as FormControl<(string | number)[]>;
    const list = control.value;
    control.setValue(list.includes(value) ? list.filter(v => v !== value) : [...list, value]);
    control.markAsTouched();
  }

  submit(): void {
    if (this.step === 1) {
      this.next();
      return;
    }
    this.showError = this.form.invalid;
    if (this.showError) return;

    this.saving = true;
    const { bdsp, participants, smme, ...details } = this.form.getRawValue();
    const staff: Participant[] = bdsp.map(id => (
      {
        type: 'bdsp',
        id,
        name: this.bdsp_staff.find(e => e.id === id)?.name ?? '',
        role: ''
      }));
    const data = {
      ...details,
      smme: smme!,
      participants: [...staff, ...(participants as Participant[])]
    };


    const request = this.id ? this.service.update(this.id, data) : this.service.create(data);
    request.subscribe({
      next: () => this.cancel(),
      error: err => {
        this.saving = false;
        console.error(err.status, err.error);
      },
    });
  }

  cancel(): void {
    this.router.navigate(['/assessments/events']);
  }
}