import { Component, Injectable, OnInit, inject } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { AssessmentEvent } from '../assessment-event/assessment-event.model';
import { AssessmentEventService } from '../assessment-event/services/assessment-event.service';
import { AssessmentTypeService, Check } from '../types-categories/assessment-types/assessment-types.component';

interface Block {
  type: string;
  category: string;
  sub: string;
  findings: string;
  checks: (Check & { rating: string })[];
}

interface Submitted {
  smme: string;
  type: string;
  category: string;
  findings: string;
  date: Date;
}

// Mock storage until the backend is ready
@Injectable({ providedIn: 'root' })
export class BusinessAssessmentService {
  submitted: Submitted[] = [];
  draft?: { eventId: number | null; blocks: Block[] };
}

const emptyBlock = (): Block => ({ type: '', category: '', sub: '', findings: '', checks: [] });

@Component({
  selector: 'app-business-assessment',
  standalone: false,
  template: ` <div class="nw-stack">
    <app-page-header title="Business assessment" subtitle="Complete checks and record findings"></app-page-header>
    <div class="tabs">
      <button type="button" [class.on]="view === 'form'" (click)="view = 'form'">Assessment form</button>
      <button type="button" [class.on]="view === 'list'" (click)="view = 'list'; message = ''">List view</button>
    </div>
    <p class="done" role="status" *ngIf="message">{{ message }}</p>

    <ng-container *ngIf="view === 'form'">
      <a *ngIf="eventId" class="nw-btn-primary" [routerLink]="['/assessments/business', eventId]">Open questionnaire</a>
      <app-card>
        <label
          >Assessment event *
          <select class="nw-input" [(ngModel)]="eventId">
            <option [ngValue]="null" disabled>Select an event</option>
            <option *ngFor="let e of events" [ngValue]="e.id">
              {{ e.smme.name }}, {{ e.assessment_date | date: 'dd MMM yyyy' }}
            </option>
          </select>
        </label>
      </app-card>

      <app-card *ngFor="let b of blocks; let i = index" [title]="'Assessment ' + (i + 1)">
        <button card-actions type="button" class="nw-btn-ghost" *ngIf="blocks.length > 1" (click)="blocks.splice(i, 1)">
          Remove
        </button>
        <div class="nw-grid">
          <label
            >Assessment type *
            <select class="nw-input" [(ngModel)]="b.type" (ngModelChange)="b.category = ''; load(b)">
              <option value="" disabled>Select type</option>
              <option *ngFor="let t of types" [value]="t.name">{{ t.name }}</option>
            </select>
          </label>

          <label
            >Category *
            <select class="nw-input" [(ngModel)]="b.category" (ngModelChange)="load(b)">
              <option value="" disabled>Select category</option>
              <option *ngFor="let c of categories(b)" [value]="c.name">{{ c.name }}</option>
            </select>
          </label>

          <label
            >Sub-category (optional)
            <select class="nw-input" [(ngModel)]="b.sub">
              <option value="">All</option>
              <option *ngFor="let s of subs(b)" [value]="s">{{ s }}</option>
            </select>
          </label>
        </div>

        <p class="nw-muted" *ngIf="!b.checks.length">
          Choose a type and category to see its checks. Add missing ones under Types and categories.
        </p>
        <p class="nw-muted" *ngIf="b.checks.length">{{ rated(b) }} of {{ visible(b).length }} checks done</p>

        <fieldset *ngFor="let c of visible(b); let j = index">
          <legend>{{ j + 1 }}. {{ c.text }}</legend>
          <div class="rating">
            <label *ngFor="let r of ratings" [class.on]="c.rating === r">
              <input type="radio" [name]="'r' + i + '-' + b.checks.indexOf(c)" [value]="r" [(ngModel)]="c.rating" />
              {{ r }}
            </label>
          </div>
        </fieldset>

        <label
          >Findings
          <textarea class="nw-input" rows="5" [(ngModel)]="b.findings"></textarea>
        </label>
      </app-card>

      <div><button type="button" class="nw-btn-ghost" (click)="add()">+ Add another assessment</button></div>

      <div class="footer">
        <span class="nw-muted" *ngIf="!ready">Select an event and rate every check to submit.</span>
        <button type="button" class="nw-btn-ghost" (click)="saveDraft()">Save draft</button>
        <button type="button" class="nw-btn-primary" [disabled]="!ready" (click)="submit()">Submit assessment</button>
      </div>
    </ng-container>

    <app-card title="Submitted business assessments" *ngIf="view === 'list'">
      <input
        class="nw-input"
        [(ngModel)]="search"
        aria-label="Search assessments"
        placeholder="Search by SMME, type or category"
      />
      <p class="nw-muted" *ngIf="!filtered.length">No submitted assessments to show.</p>
      <div class="nw-table-wrap" *ngIf="filtered.length">
        <table class="nw-table">
          <thead>
            <tr>
              <th>SMME</th>
              <th>Type</th>
              <th>Category</th>
              <th>Findings</th>
              <th>Date</th>
            </tr>
          </thead>
          <tbody>
            <tr *ngFor="let s of filtered">
              <td>{{ s.smme }}</td>
              <td>{{ s.type }}</td>
              <td>{{ s.category }}</td>
              <td>{{ s.findings || '-' }}</td>
              <td>{{ s.date | date: 'dd MMM yyyy' }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </app-card>
  </div>`,
  styles: [
    `
      .tabs {
        display: flex;
        gap: 4px;
        border-bottom: 1px solid var(--nw-border, #dce6e6);
      }
      .tabs button {
        padding: 10px 16px;
        border: 0;
        border-bottom: 3px solid transparent;
        background: transparent;
        cursor: pointer;
        color: var(--nw-muted, #5b7372);
      }
      .tabs button.on {
        border-color: #086868;
        color: #086868;
        font-weight: 600;
      }
      .nw-grid,
      fieldset,
      .nw-table-wrap,
      p {
        margin-bottom: 16px;
      }
      fieldset {
        border: 1px solid var(--nw-border, #dce6e6);
        border-radius: 10px;
        padding: 12px;
      }
      legend {
        float: none;
        width: auto;
        margin: 0;
        padding: 0 4px;
        font-size: 14px;
      }
      .rating {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
      }
      .rating label {
        flex-direction: row;
        align-items: center;
        gap: 8px;
        padding: 8px 14px;
        cursor: pointer;
        border: 1px solid var(--nw-border, #dce6e6);
        border-radius: 999px;
      }
      .rating label.on {
        border-color: #086868;
        background: var(--nw-tint, #e6f2f2);
        font-weight: 600;
      }
      .footer {
        display: flex;
        flex-wrap: wrap;
        justify-content: flex-end;
        align-items: center;
        gap: 12px;
      }
      .done {
        margin: 0;
        padding: 12px;
        border-radius: 10px;
        background: #e6f7ee;
        color: #055e31;
      }
      input[aria-label] {
        margin-bottom: 12px;
      }
    `,
  ],
})
export class BusinessAssessmentComponent implements OnInit {
  private store = inject(BusinessAssessmentService);
  private eventService = inject(AssessmentEventService);
  private route = inject(ActivatedRoute);
  types = inject(AssessmentTypeService).types;

  events: AssessmentEvent[] = [];
  eventId: number | null = null;
  blocks: Block[] = [emptyBlock()];
  ratings = ['Meets', 'Partly', 'Does not meet'];
  view: 'form' | 'list' = 'form';
  search = '';
  message = '';

  ngOnInit(): void {
    this.eventService.getAll().subscribe((events) => (this.events = events));
    if (this.store.draft) ({ eventId: this.eventId, blocks: this.blocks } = this.store.draft);
    const event = Number(this.route.snapshot.queryParamMap.get('event'));
    if (event) this.eventId = event;
  }

  categories(b: Block) {
    return this.types.find((t) => t.name === b.type)?.categories ?? [];
  }

  load(b: Block): void {
    const category = this.categories(b).find((c) => c.name === b.category);
    b.checks = (category?.checks ?? []).map((c) => ({ ...c, rating: '' }));
    b.sub = '';
  }

  subs(b: Block): string[] {
    return [...new Set(b.checks.map((c) => c.sub).filter(Boolean))];
  }

  visible(b: Block) {
    return b.sub ? b.checks.filter((c) => c.sub === b.sub) : b.checks;
  }

  rated(b: Block): number {
    return this.visible(b).filter((c) => c.rating).length;
  }

  get ready(): boolean {
    return (
      this.eventId !== null && this.blocks.every((b) => b.checks.length > 0 && this.rated(b) === this.visible(b).length)
    );
  }

  get filtered(): Submitted[] {
    const term = this.search.trim().toLowerCase();
    return this.store.submitted.filter((s) => `${s.smme} ${s.type} ${s.category}`.toLowerCase().includes(term));
  }

  add(): void {
    this.blocks.push(emptyBlock());
  }

  saveDraft(): void {
    this.store.draft = { eventId: this.eventId, blocks: this.blocks };
    this.message = 'Draft saved. It stays until you refresh the page.';
  }

  submit(): void {
    const smme = this.events.find((e) => e.id === this.eventId)!.smme.name;
    this.store.submitted.push(
      ...this.blocks.map(({ type, category, findings }) => ({ smme, type, category, findings, date: new Date() })),
    );
    this.store.draft = undefined;
    this.eventId = null;
    this.blocks = [emptyBlock()];
    this.message = 'Assessment submitted.';
  }
}