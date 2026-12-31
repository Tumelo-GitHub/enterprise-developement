import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';

import { EventListComponent } from './assessment-event/event-list/event-list.component';
import { EventFormComponent } from './assessment-event/event-form/event-form.component';
import { EventDetailComponent } from './assessment-event/event-detail/event-detail.component';
import { AssessmentTypesComponent } from './types-categories/assessment-types/assessment-types.component';
import { BusinessAssessmentComponent } from './business-assessment/business-assessment.component';
import { QuestionnaireComponent } from './business-assessment/questionnaire/questionnaire.component';
import { AssessmentDetailComponent } from './business-assessment/assessment-detail/assessment-detail.component';

const routes: Routes = [
  { path: '', redirectTo: 'events', pathMatch: 'full' },
  { path: 'events', component: EventListComponent },
  { path: 'events/new', component: EventFormComponent },
  { path: 'events/:id', component: EventDetailComponent },
  { path: 'events/:id/edit', component: EventFormComponent },
  { path: 'types', component: AssessmentTypesComponent },
  { path: 'business', component: BusinessAssessmentComponent },
  { path: 'business/:id', component: AssessmentDetailComponent },
  { path: 'business/:id/questionnaire', component: QuestionnaireComponent },
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class AssessmentsRoutingModule { }
