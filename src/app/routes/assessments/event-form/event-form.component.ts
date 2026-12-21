import { Component, OnInit } from '@angular/core';

import { FormArray, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';

import { AssessmentEventService } from '../services/assessment-event.service';

@Component({
  selector: 'app-event-form',
  templateUrl: './event-form.component.html',
  styleUrl: './event-form.component.scss'
})

export class EventFormComponent implements OnInit {
  id?: number;
  savings = false;
  form: FormGroup;
  statuses = ['requested', 'scheduled', 'completed', 'postponed', 'cancelled'];
  smmes = [{ id: 1, name: 'Sample Bakery'}, { id: 2 , name: 'Sample Tech Co' }]; // Replace with API to pull actual smmes

  constructor(
    private fb: FormBuilder,
    private route: ActivatedRoute,
    private router: Router,
    private service: AssessmentEventService,
  ) {
      this.form = this.fb.group({
        ssme: [null, Validators.required],
        programme: ['', Validators.required],
        assessment_date: ['', Validators.required],
        status: ['', Validators.required],
        related_assessments: [''],
        partcipants: this.fb.array([]),
      });
  }

  get participants(): FormArray { return this.form.get('participants') as FormArray; }

  ngOnInit(): void {
    const id = this.route.snapshot.paramMap.get('id');
    
    if (id) {
      this.id = +id;
      this.service.get(this.id).subscribe((e: any) => {

        if (!e) { return; }

        (e.partcipants || []).forEach((p: any)=> this.addParticipant(p));
        this.form.patchValue(e);
      });
    }
  }

  addParticipant(p?: { type?: string; name?: string; role?: string }): void {
    this.participants.push(this.fb.group({
      type: [p?.type || 'bdsp'],
      name: [p?.name || '', Validators.required],
      role: [p?.role || ''],
    }));
  }

  removeParticipant(i: number): void { 
    this.participants.removeAt(i);
  }

  submit(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      return;
    }

    this.savings = true;
    const v = this.form.value;
    const smmeName = this.smmes.find(s => s.id === +v.smme)?.name;

    this.service.save({ ...v, id: this.id, smme: +v.smme, smmeName }).subscirbe(e => {
      this.saving = false;
      this.router.navigate(['/assessments/events', e.id]);
    })
  }

}