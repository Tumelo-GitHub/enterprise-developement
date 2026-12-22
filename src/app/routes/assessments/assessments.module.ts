import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';

import { FormsModule, ReactiveFormsModule } from '@angular/forms';
import { SharedModule } from '../../shared/shared.module';

import { AssessmentsRoutingModule } from './assessments-routing.module';
import { EventListComponent } from './event-list/event-list.component';
import { EventFormComponent } from './event-form/event-form.component';
import { EventDetailComponent } from './event-detail/event-detail.component';
import { AssessmentTypesComponent } from './assessment-types/assessment-types.component';


@NgModule({
  declarations: [
    EventListComponent,
    EventFormComponent,
    EventDetailComponent,
    AssessmentTypesComponent
  ],
  imports: [
    CommonModule,
    SharedModule,
    FormsModule,
    ReactiveFormsModule,
    AssessmentsRoutingModule
  ]
})
export class AssessmentsModule { }
