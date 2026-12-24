import { Component, Injectable, inject } from '@angular/core';

export interface Check { text: string; sub: string; }
export interface Category { name: string; checks: Check[]; }
export interface AssessmentType { name: string; description: string; categories: Category[]; }

// Mock data until the backend is ready
@Injectable({ providedIn: 'root' })
export class AssessmentTypeService {
  types: AssessmentType[] = [
    {
      name: 'Baseline Diagnostic',
      description: 'Initial SMME readiness intake.',
      categories: [{ name: 'Financial Readiness', checks: [
        { text: 'Monthly bank statements reconciled', sub: 'Bookkeeping & Cashflow' },
        { text: '12-month cashflow forecast maintained', sub: 'Forecasting' },
      ] }],
    },
    { name: 'Mid-Term Growth Review', description: 'Six-month progress check.', categories: [] },
    { name: 'Financial & Tax Readiness', description: 'Funding and compliance audit.', categories: [] },
    { name: 'Exit & Graduation Audit', description: 'Final programme sign-off.', categories: [] },
  ];
}

@Component({
  selector: 'app-assessment-types',
  standalone: false,
  template: `
    <div class="nw-stack">
      <app-page-header title="Assessment types and categories"
        subtitle="Set up types, categories and checks">
        <button type="button" class="nw-btn-primary" (click)="openType()">+ New type</button>
      </app-page-header>

      <div class="layout">
        <app-card title="Types">
          <p class="nw-muted" *ngIf="!types.length">No types yet. Add one with New type.</p>
          <button type="button" class="type" *ngFor="let t of types"
            [class.selected]="t === selected" (click)="select(t)">
            <strong>{{ t.name }}</strong>
            <span class="nw-muted nw-small">{{ t.categories.length }} categories</span>
          </button>
        </app-card>

        <app-card *ngIf="draft" [title]="editing ? 'Edit type' : 'New type'">
          <label>Type name *
            <input class="nw-input" [(ngModel)]="draft.name">
          </label>
          <label>Type description
            <textarea class="nw-input" rows="3" [(ngModel)]="draft.description"></textarea>
          </label>
          <div class="row end">
            <button type="button" class="nw-btn-ghost" (click)="draft = undefined">Cancel</button>
            <button type="button" class="nw-btn-primary" [disabled]="!draft.name.trim()" (click)="saveType()">Save type</button>
          </div>
        </app-card>

        <app-card *ngIf="selected && !draft" [title]="selected.name">
          <p class="nw-muted">{{ selected.description }}</p>
          <div class="row">
            <button type="button" class="nw-btn-ghost" (click)="openType(selected)"><mat-icon>edit</mat-icon>Edit type</button>
            <button type="button" class="nw-btn-ghost danger" (click)="ask(selected)"><mat-icon>delete</mat-icon>Delete type</button>
          </div>
          <div class="row" *ngIf="pending === selected">
            <span>Delete this type and all its categories?</span>
            <button type="button" class="nw-btn-primary" (click)="removeType()">Confirm delete</button>
            <button type="button" class="nw-btn-ghost" (click)="pending = undefined">Cancel</button>
          </div>

          <div class="row">
            <input #category class="nw-input grow" aria-label="Category name" placeholder="New category name">
            <button type="button" class="nw-btn-primary" (click)="addCategory(category)">Add category</button>
          </div>

          <details *ngFor="let c of selected.categories">
            <summary>{{ c.name }} <span class="nw-muted nw-small">{{ c.checks.length }} checks</span></summary>
            <div class="row" *ngFor="let check of c.checks; let i = index">
              <span class="grow">{{ i + 1 }}. {{ check.text }}</span>
              <span class="nw-muted nw-small">{{ check.sub }}</span>
              <button type="button" class="nw-icon-btn" aria-label="Delete check" (click)="c.checks.splice(i, 1)">
                <mat-icon>delete</mat-icon>
              </button>
            </div>
            <div class="row">
              <input #text class="nw-input grow" aria-label="Check" placeholder="New check">
              <input #sub class="nw-input grow" aria-label="Sub-category" placeholder="Sub-category (optional)">
              <button type="button" class="nw-btn-ghost" (click)="addCheck(c, text, sub)">Add check</button>
            </div>
            <div class="row">
              <button type="button" class="nw-btn-ghost danger" (click)="ask(c)"><mat-icon>delete</mat-icon>Delete category</button>
              <ng-container *ngIf="pending === c">
                <span>This also removes {{ c.checks.length }} checks.</span>
                <button type="button" class="nw-btn-primary" (click)="removeCategory(c)">Confirm delete</button>
                <button type="button" class="nw-btn-ghost" (click)="pending = undefined">Cancel</button>
              </ng-container>
            </div>
          </details>
        </app-card>
      </div>
    </div>`,
  styles: [`
    .nw-btn-ghost { display: inline-flex; align-items: center; gap: 6px; border: 1.5px solid #086868; color: #086868; font-weight: 600; }
    .nw-btn-ghost:hover { background: var(--nw-tint, #E6F2F2); }
    .nw-btn-ghost.danger { border-color: #8F1D1D; color: #8F1D1D; }
    .nw-btn-ghost.danger:hover { background: #FDECEC; }
    .nw-btn-ghost:focus-visible { outline: 2px solid #0898A8; outline-offset: 2px; }
    .nw-btn-ghost mat-icon { font-size: 18px; width: 18px; height: 18px; }
    app-card label { margin-bottom: 16px; }
    .layout { display: grid; grid-template-columns: minmax(220px, 1fr) 3fr; gap: 24px; align-items: start; }
    @media (max-width: 900px) { .layout { grid-template-columns: 1fr; } }
    .type { display: flex; flex-direction: column; gap: 4px; width: 100%; text-align: left; padding: 12px; margin-bottom: 8px;
      border: 1px solid var(--nw-border, #DCE6E6); border-radius: 10px; background: transparent; cursor: pointer; }
    .type.selected { border-color: #086868; background: var(--nw-tint, #E6F2F2); }
    .row { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; margin-top: 12px; }
    .end { justify-content: flex-end; }
    .row .grow { flex: 1 1 200px; width: auto; }
    details { margin-top: 16px; padding: 12px; border: 1px solid var(--nw-border, #DCE6E6); border-radius: 10px; }
    summary { cursor: pointer; font-weight: 600; }
  `],
})
export class AssessmentTypesComponent {
  types = inject(AssessmentTypeService).types;
  selected?: AssessmentType = this.types[0];
  draft?: { name: string; description: string };
  editing?: AssessmentType;
  pending?: AssessmentType | Category;

  select(t: AssessmentType): void {
    this.selected = t;
    this.pending = undefined;
  }

  openType(t?: AssessmentType): void {
    this.editing = t;
    this.draft = { name: t?.name ?? '', description: t?.description ?? '' };
  }

  saveType(): void {
    if (this.editing) {
      Object.assign(this.editing, this.draft);
    } else {
      const type = { ...this.draft!, categories: [] };
      this.types.push(type);
      this.select(type);
    }
    this.draft = undefined;
  }

  ask(item: AssessmentType | Category): void {
    this.pending = item;
  }

  removeType(): void {
    this.types.splice(this.types.indexOf(this.selected!), 1);
    this.selected = this.types[0];
    this.pending = undefined;
    this.draft = undefined;
  }

  addCategory(input: HTMLInputElement): void {
    const name = input.value.trim();
    if (!name) return;
    this.selected!.categories.push({ name, checks: [] });
    input.value = '';
  }

  removeCategory(c: Category): void {
    this.selected!.categories.splice(this.selected!.categories.indexOf(c), 1);
    this.pending = undefined;
  }

  addCheck(c: Category, text: HTMLInputElement, sub: HTMLInputElement): void {
    if (!text.value.trim()) return;
    c.checks.push({ text: text.value.trim(), sub: sub.value.trim() });
    text.value = sub.value = '';
  }
}