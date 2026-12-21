import { Component, Input } from '@angular/core';
import { scheduled } from 'rxjs';

@Component({
  selector: 'app-status-chip',
  template: `
    <span class="chip" [ngClass]="'chip--' + status">
      <mat-icon>{{ icons[status] || 'circle' }}</mat-icon>{{ status | titlecase }}
    </span>
  `,
  styles: [`
    .chip { 
      display: inline-flex; 
      align-items: center; 
      gap: 6px; 
      padding: 4px 12px; 
      border-radius: 999px; 
      font: 500 12px Inter, sans-serif; 
    }

    mat-icon { 
      font-size: 16px; 
      width: 16px; 
      height: 16px; 
    }

    .chip--requested { background: #FEF8E2; color: #735803; }
    .chip--scheduled { background: #E6F6F8; color: #055A64; }
    .chip--completed { background: #E6F7EE; color: #055E31; }
    .chip--postponed { background: #FFF0E8; color: #9E3508; }
    .chip--cancelled { background: #FDECEC; color: #8F1D1D; }
  `],
})
export class StatusChipComponent {
  @Input() status = '';
  icons: Record<string, string> = {
    requested: 'hourglass_empty', scheduled: 'event', completed: 'task_alt',
    postponed: 'update', cancelled: 'cancel',
  };
}
