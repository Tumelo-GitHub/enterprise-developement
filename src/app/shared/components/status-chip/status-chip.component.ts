import { Component, Input } from '@angular/core';

@Component({
  selector: 'app-status-chip',
  template: `
    <span class="chip" [ngClass]="'chip--' + status">
      <mat-icon>{{ icons[status] || 'circle' }}</mat-icon>{{ status.replace('_', ' ') | titlecase }}
    </span>
  `,
  styles: [`
    .chip { display: inline-flex; align-items: center; gap: 6px; padding: 4px 12px; border-radius: 999px; font: 500 12px Inter, sans-serif; }
    mat-icon { font-size: 16px; width: 16px; height: 16px; }
    .chip--draft { background: #EEF1F1; color: #3F5352; }
    .chip--scheduled { background: #E6F6F8; color: #055A64; }
    .chip--in_progress { background: #FEF8E2; color: #735803; }
    .chip--assessed, .chip--approved { background: #E6F7EE; color: #055E31; }
    .chip--under_review { background: #FFF0E8; color: #9E3508; }
    .chip--declined { background: #FDECEC; color: #8F1D1D; }
  `],
})
export class StatusChipComponent {
  @Input() status = '';
  icons: Record<string, string> = {
    draft: 'edit_note', scheduled: 'event', in_progress: 'pending', assessed: 'task_alt',
    under_review: 'rate_review', approved: 'check_circle', declined: 'cancel',
  };
}