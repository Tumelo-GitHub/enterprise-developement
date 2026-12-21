import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';

import { AssessmentsRoutingModule } from './assessments-routing.module';
import { EventListComponent } from './event-list/event-list.component';
import { EventFormComponent } from './event-form/event-form.component';
import { EventDetailComponent } from './event-detail/event-detail.component';


@NgModule({
  declarations: [
    EventListComponent,
    EventFormComponent,
    EventDetailComponent
  ],
  imports: [
    CommonModule,
    AssessmentsRoutingModule
  ]
})
export class AssessmentsModule { }
