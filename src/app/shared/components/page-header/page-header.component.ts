import { Component, Input } from '@angular/core';

@Component({
  selector: 'app-page-header',
  template: `
    <div class="head">
      <div>
        <h1>{{ title }}</h1>
        <p *ngIf="subtitle">{{ subtitle }}</p>
      </div>

      <div class="actions"><ng-content></ng-content></div>
    </div>
  `,
  styles: [`
    .head { 
      display: flex; 
      justify-content: space-between; 
      align-items: center; 
      flex-wrap: wrap; 
      gap: 16px; 
      margin-bottom: 16px; 
    }

    h1 { 
      margin: 0; 
      font: 600 28px/34px Poppins, sans-serif; 
      color: var(--nw-heading, #086868); 
    }

    p { 
      margin: 4px 0 0;
      font-size: 12px; 
      color: var(--nw-muted, #5B7372); 
    }

    .actions { 
      display: flex; 
      align-items: center; 
      gap: 12px; 
    }`]
})
export class PageHeaderComponent {
  @Input() title = '';
  @Input() subtitle = '';
}
