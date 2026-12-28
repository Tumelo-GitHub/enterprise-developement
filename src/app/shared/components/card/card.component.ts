import { Component, Input } from '@angular/core';

@Component({
  selector: 'app-card',
  template: `
    <section class="card">
      <div class="head" *ngIf="title">
        <h2>{{ title }}</h2>
        <div><ng-content select="[card-actions]"></ng-content></div>
      </div>
      <ng-content></ng-content>
    </section>
  `,
  styles: [`
    .card { 
      background: var(--nw-surface, #fff); 
      border: 1px solid var(--nw-border, #DCE6E6); 
      border-radius: 14px; 
      padding: 16px; 
    }

    .head { 
      display: flex; 
      justify-content: space-between; 
      align-items: center; 
      margin-bottom: 12px; 
    }

    h2 { 
      margin: 0; 
      font: 600 18px Poppins, sans-serif; 
      color: var(--nw-heading, #086868); 
    }
  `],
})
export class CardComponent {
  @Input() title = '';
}
