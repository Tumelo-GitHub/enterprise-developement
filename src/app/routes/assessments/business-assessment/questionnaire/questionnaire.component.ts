import { Component, ElementRef, HostListener, OnInit } from '@angular/core';
import { AbstractControl, FormArray, FormControl, FormGroup, ValidatorFn, Validators } from '@angular/forms';
import { ActivatedRoute } from '@angular/router';
import { forkJoin } from 'rxjs';
import { IColumn, IField, ISectionConfig, SECTIONS } from '../config/questionnaire.config';
import { IAssessment, ISectionSummary, SectionData, STATUS_LABELS } from '../models/assessment.model';
import { AssessmentService } from '../services/assessment.service';

@Component({
  selector: 'app-questionnaire',
  templateUrl: './questionnaire.component.html',
})
export class QuestionnaireComponent implements OnInit {
  assessment?: IAssessment;
  sections: ISectionSummary[] = [];
  config?: ISectionConfig;
  form: FormGroup = new FormGroup({});
  complete = new FormControl(false, { nonNullable: true });
  index = 0;
  busy = true;
  error = '';
  notice = '';
  labels = STATUS_LABELS;

  private assessmentId = 0;
  private version = 0;
  private loaded: SectionData = {};

  constructor(
    private route: ActivatedRoute,
    private service: AssessmentService,
    private host: ElementRef<HTMLElement>,
  ) {}

  ngOnInit(): void {
    this.assessmentId = Number(this.route.snapshot.paramMap.get('id'));
    forkJoin({
      assessment: this.service.getAssessment(this.assessmentId),
      sections: this.service.getSections(this.assessmentId),
    }).subscribe({
      next: ({ assessment, sections }) => {
        this.assessment = assessment.data;
        this.sections = sections.data;
        const key = this.route.snapshot.queryParamMap.get('section');
        this.open(
          Math.max(
            0,
            this.sections.findIndex((s) => s.key === key),
          ),
        );
      },
      error: (err) => this.fail(err),
    });
  }

  @HostListener('window:beforeunload', ['$event'])
  warnUnsaved(event: BeforeUnloadEvent): void {
    if (this.isDirty) {
      event.preventDefault();
      event.returnValue = '';
    }
  }

  get isDirty(): boolean {
    return this.form.dirty || this.complete.dirty;
  }

  get completedCount(): number {
    return this.sections.filter((s) => s.is_complete).length;
  }

  get percent(): number {
    return this.sections.length ? Math.round((this.completedCount / this.sections.length) * 100) : 0;
  }

  /** Changes section, saving first if something was edited */
  goTo(target: number): void {
    if (this.busy || target < 0 || target >= this.sections.length || target === this.index) {
      return;
    }
    this.isDirty ? this.save(target) : this.open(target);
  }

  save(thenOpen?: number): void {
    if (this.busy || !this.config) {
      return;
    }
    this.error = '';
    this.notice = '';

    if (this.form.invalid) {
      this.form.markAllAsTouched();
      this.error = 'Please correct the highlighted fields before saving.';
      return;
    }

    const data = this.payload(this.config);
    if (this.complete.value) {
      const missing = this.fields(this.config)
        .filter((f) => f.required && data[f.key] == null)
        .map((f) => f.label);
      if (missing.length) {
        this.error = `Required to complete this section: ${missing.join(', ')}`;
        return;
      }
    }

    this.busy = true;
    this.service
      .saveSection(this.assessmentId, this.config.key, {
        data,
        mark_complete: this.complete.value,
        version: this.version,
      })
      .subscribe({
        next: ({ data: saved }) => {
          this.version = saved.version;
          this.loaded = saved.data;
          this.sections[this.index].is_complete = saved.is_complete;
          this.form.markAsPristine();
          this.complete.reset(saved.is_complete);
          this.busy = false;
          this.notice = 'Saved';
          if (thenOpen !== undefined) {
            this.open(thenOpen);
          }
        },
        error: (err) => this.fail(err),
      });
  }

  control(field: IField): FormControl {
    return this.form.get(field.key) as FormControl;
  }

  cell(row: FormGroup, column: IColumn): FormControl {
    return row.get(column.key) as FormControl;
  }

  rows(field: IField): FormGroup[] {
    return this.array(field).controls;
  }

  addRow(field: IField): void {
    this.array(field).push(this.buildRow(field, {}));
    this.form.markAsDirty();
  }

  removeRow(field: IField, i: number): void {
    this.array(field).removeAt(i);
    this.form.markAsDirty();
  }

  computed(column: IColumn, row: FormGroup): string {
    const value = column.compute ? column.compute(row.value) : null;
    return value == null ? '-' : value.toFixed(column.suffix ? 1 : 2) + (column.suffix ?? '');
  }

  summary(field: IField): string {
    return field.summary ? field.summary(this.array(field).value) : '';
  }

  private open(target: number): void {
    const section = this.sections[target];
    const config = SECTIONS.find((s) => s.key === section?.key);
    if (!config) {
      this.busy = false;
      this.error = `No questions are configured for "${section?.title ?? 'this section'}".`;
      return;
    }
    this.busy = true;
    this.error = '';
    this.service.getSection(this.assessmentId, config.key).subscribe({
      next: ({ data }) => {
        this.loaded = data.data;
        this.version = data.version;
        this.form = this.buildForm(config, data.data);
        this.complete.reset(data.is_complete);
        this.config = config;
        this.index = target;
        this.busy = false;
        setTimeout(() => {
          const page = this.host.nativeElement;
          page.firstElementChild?.scrollIntoView();
          page.querySelector('.tabs .on')?.scrollIntoView({ block: 'nearest', inline: 'center' });
        });
      },
      error: (err) => this.fail(err),
    });
  }

  private fail(err: any): void {
    this.busy = false;
    this.error = err?.error?.message ?? 'Something went wrong. Please try again.';
  }

  private fields(config: ISectionConfig): IField[] {
    return config.groups.flatMap((g) => g.fields);
  }

  private array(field: IField): FormArray<FormGroup> {
    return this.form.get(field.key) as FormArray<FormGroup>;
  }

  private buildForm(config: ISectionConfig, data: SectionData): FormGroup {
    const controls: Record<string, AbstractControl> = {};
    for (const f of this.fields(config)) {
      const value = data[f.key];
      if (f.type === 'table') {
        const rows: SectionData[] =
          Array.isArray(value) && value.length
            ? value
            : Array.from({ length: f.rows ?? 3 }, (_, i) => f.defaults?.[i] ?? {});
        controls[f.key] = new FormArray(rows.map((r) => this.buildRow(f, r)));
      } else {
        const initial = f.type === 'list' ? (value ?? []).join(', ') : (value ?? null);
        controls[f.key] = new FormControl(initial, this.validators(f));
      }
    }
    return new FormGroup(controls);
  }

  private buildRow(field: IField, row: SectionData): FormGroup {
    const controls: Record<string, AbstractControl> = {};
    for (const c of field.columns ?? []) {
      if (!c.compute) {
        controls[c.key] = new FormControl(row[c.key] ?? null, this.validators(c));
      }
    }
    return new FormGroup(controls);
  }

  private validators(c: IColumn): ValidatorFn[] {
    const list: ValidatorFn[] = [];
    if (c.min !== undefined) {
      list.push(Validators.min(c.min));
    }
    if (c.max !== undefined) {
      list.push(Validators.max(c.max));
    }
    if (c.pattern) {
      list.push(Validators.pattern(c.pattern));
    }
    if (c.email) {
      list.push(Validators.email);
    }
    return list;
  }

  private payload(config: ISectionConfig): SectionData {
    const raw: SectionData = this.form.getRawValue();
    const result: SectionData = { ...this.loaded };
    for (const f of this.fields(config)) {
      const value = raw[f.key];
      if (f.type === 'table') {
        result[f.key] = (value as SectionData[])
          .map((row) => {
            const cleaned: SectionData = {};
            Object.keys(row).forEach((k) => (cleaned[k] = this.clean(row[k])));

            return cleaned;
          })
          .filter((row) => Object.values(row).some((v) => v !== null));

      } else if (f.type === 'list') {
        result[f.key] = String(value ?? '')
          .split(',')
          .map((v) => v.trim())
          .filter((v) => v);
      } else {
        result[f.key] = this.clean(value);
      }
    }

    return result;
  }

  /** The API expects null for empty values */
  private clean(value: any): any {
    const v = typeof value === 'string' ? value.trim() : value;
    return v === '' || v === undefined ? null : v;
  }
}
