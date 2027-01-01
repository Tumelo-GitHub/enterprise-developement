import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';

import { FormsModule, ReactiveFormsModule } from '@angular/forms';
import { SharedModule } from '../../shared/shared.module';

import { AssessmentsRoutingModule } from './assessments-routing.module';
import { EventListComponent } from './assessment-event/event-list/event-list.component';
import { EventFormComponent } from './assessment-event/event-form/event-form.component';
import { EventDetailComponent } from './assessment-event/event-detail/event-detail.component';
import { AssessmentTypesComponent } from './types-categories/assessment-types/assessment-types.component';
import { BusinessAssessmentComponent } from './business-assessment/business-assessment.component';
import { QuestionnaireComponent } from './business-assessment/questionnaire/questionnaire.component';
import { AssessmentDetailComponent } from './business-assessment/assessment-detail/assessment-detail.component';

@NgModule({
  declarations: [
    EventListComponent,
    EventFormComponent,
    EventDetailComponent,
    AssessmentTypesComponent,
    BusinessAssessmentComponent,
    QuestionnaireComponent,
    AssessmentDetailComponent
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
