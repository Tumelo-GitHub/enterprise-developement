import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';

// Admin
import { AdminLayoutComponent } from '../theme/admin-layout/admin-layout.component';

// Auth
import { AuthGuard, StaffGuard } from '../core';
import { AuthLayoutComponent } from '../theme/auth-layout/auth-layout.component';

// Auth Login & Register
import { LoginComponent } from './sessions/login/login.component';
import { RegisterComponent } from './sessions/register/register.component';
import { ForgotPasswordComponent } from './sessions/forgot-password/forgot-password.component';
import { PasswordResetComponent } from './sessions/password-reset/password-reset.component';

// Dashboard
import { DashboardComponent } from './dashboard/dashboard.component';

// Profile 
import { ProfileComponent } from './profile/profile.component';

const routes: Routes = [
  {
    path: '',
    component: AdminLayoutComponent,
    canActivate: [AuthGuard],
    canActivateChild: [AuthGuard],
    children: [
      {path: '', redirectTo: 'dashboard', pathMatch: 'full'},
      {path: 'dashboard', component: DashboardComponent, canActivate: [StaffGuard]},
      {path: 'user/profile', component: ProfileComponent},
      {
        path: 'administration',
        loadChildren: () => import('./administration/administration.module').then(m => m.AdministrationModule)
      },
      {
        path: 'support',
        canActivate: [StaffGuard],
        loadChildren: () => import('./business-support/business-support.module').then(m => m.BusinessSupportModule)
      },
      {
        path: 'assessments',
        canActivate: [StaffGuard],
        loadChildren: () => import('./assessments/assessments.module').then(m => m.AssessmentsModule)
      }
    ]
  },
  {
    path: 'auth',
    component: AuthLayoutComponent,
    children: [
      {path: 'login', component: LoginComponent},
      {path: 'register', component: RegisterComponent},
      {path: 'forgot-password', component: ForgotPasswordComponent},
      {path: 'password-reset', component: PasswordResetComponent}
    ]
  },
  { path: '**', redirectTo: 'dashboard' },
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class RoutesRoutingModule { }
