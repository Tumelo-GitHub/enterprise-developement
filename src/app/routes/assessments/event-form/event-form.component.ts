import { Component, OnInit, inject } from '@angular/core';
import { FormArray, FormBuilder, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { EventStatus, Participant } from '../assessment-event.model';
import { AssessmentEventService } from '../services/assessment-event.service';
import { AssessmentTypeService } from '../assessment-types/assessment-types.component';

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

  smmes = this.service.smmes;
  programmes = this.service.programmes;
  assessmentTypes = this.service.assessmentTypes;
  bdspStaff = this.service.bdspStaff;
  statuses: EventStatus[] = ['draft', 'scheduled', 'in_progress', 'assessed', 'under_review', 'approved', 'declined'];
  groups = [
    { type: 'smme' as const, title: 'SMME participants' },
    { type: 'other' as const, title: 'Generic participants' },
  ];

  form = this.fb.nonNullable.group({
    smme: this.fb.control<number | null>(null, Validators.required),
    programme: ['', Validators.required],
    // assessment_types: this.fb.nonNullable.control<string[]>([]),
    assessment_types: this.fb.nonNullable.control<string[]>([]),
    assessment_date: ['', Validators.required],
    related_assessments: [''],
    status: this.fb.nonNullable.control<EventStatus>('scheduled'),
    scheduled_by: ['', Validators.required],
    scheduled_date: [new Date().toLocaleDateString('en-CA'), Validators.required],
    status_comment: [''],
    bdsp: this.fb.nonNullable.control<string[]>([], Validators.required),
    participants: this.fb.array<any>([]),
  });

  get participants(): FormArray {
    return this.form.controls.participants;
  }

  ngOnInit(): void {
    this.form.controls.status.valueChanges.subscribe(status => {
      const { scheduled_by, scheduled_date } = this.form.controls;
      for (const control of [scheduled_by, scheduled_date]) {
        status === 'scheduled' ? control.enable() : control.disable();
      }
    });

    this.id = Number(this.route.snapshot.paramMap.get('id'));

    if (!this.id) return;
    
    this.service.get(this.id).subscribe(event => {
      if (!event) return;
      if (!this.statuses.includes(event.status)) this.statuses = [...this.statuses, event.status];
      
      const { participants, ...details } = event;
      participants.filter(p => p.type !== 'bdsp').forEach(p => this.addParticipant(p));
      this.form.patchValue({
        ...details,
        bdsp: participants.filter(p => p.type === 'bdsp').map(p => p.name),
      });
    });
  }

  addParticipant(p: Participant): void {
    this.participants.push(this.fb.nonNullable.group({ ...p }));
  }

  removeParticipant(i: number): void {
    this.participants.removeAt(i);
  }

  toggle(field: 'assessment_types' | 'bdsp', name: string): void {
    const control = this.form.controls[field];
    const list = control.value;
    control.setValue(list.includes(name) ? list.filter(n => n !== name) : [...list, name]);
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
    const staff: Participant[] = bdsp.map(name => ({ type: 'bdsp', name, role: '' }));
    const data = { ...details, smme: smme!, participants: [...staff, ...(participants as Participant[])] };

    if (data.status === 'draft') {
      data.scheduled_by = '';
      data.scheduled_date = '';
    }

    const request = this.id ? this.service.update(this.id, data) : this.service.create(data);
    request.subscribe(() => this.cancel());
  }

  cancel(): void {
    this.router.navigate(['/assessments/events']);
  }
}